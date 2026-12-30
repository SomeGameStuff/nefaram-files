import java.lang.reflect.Field;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import resaver.pex.Opcode;
import resaver.pex.Pex;
import resaver.pex.PexFile;
import resaver.pex.VData;

class MuteWithdrawalNotifications {
    private static final Map<String, Integer> MESSAGE_COUNTS = Map.of(
        "DoHungerNotification", 1,
        "DoAddictionStateChangeNotif", 2
    );

    @SuppressWarnings("unchecked")
    private static <T> List<T> readList(Object object, String name) throws ReflectiveOperationException {
        Field field = object.getClass().getDeclaredField(name);
        field.setAccessible(true);
        return (List<T>) field.get(object);
    }

    private static boolean isIdentifier(VData value, String name) {
        return value instanceof VData.ID id && id.getValue().toString().equalsIgnoreCase(name);
    }

    private static Pex.Function find(Pex script, String name) throws ReflectiveOperationException {
        List<Pex.State> states = readList(script, "STATES");
        var matches = states.stream()
            .flatMap(state -> state.FUNCTIONS.stream())
            .filter(function -> function.NAME.toString().equalsIgnoreCase(name))
            .toList();
        if (matches.size() != 1) {
            throw new IllegalStateException("Expected one function: " + name);
        }
        return matches.getFirst();
    }

    public static void main(String[] args) throws Exception {
        Path input = Path.of(args[0]);
        Path output = Path.of(args[1]);
        PexFile file = PexFile.readScript(input);
        Path roundTrip = Files.createTempFile("ahm-pex-roundtrip-", ".pex");
        try {
            PexFile.writeScript(file, roundTrip);
            if (!Arrays.equals(Files.readAllBytes(input), Files.readAllBytes(roundTrip))) {
                throw new IllegalStateException("ReSaver did not reproduce the input PEX byte for byte");
            }
            Pex script = file.SCRIPTS.getFirst();
            for (var entry : MESSAGE_COUNTS.entrySet()) {
                Pex.Function function = find(script, entry.getKey());
                List<Pex.Function.Instruction> instructions = readList(function, "INSTRUCTIONS");
                int replaced = 0;
                for (int index = 0; index < instructions.size(); index++) {
                    var instruction = instructions.get(index);
                    if (instruction.OPCODE == Opcode.CALLSTATIC &&
                        isIdentifier(instruction.ARGS.get(0), "Debug") &&
                        isIdentifier(instruction.ARGS.get(1), "Notification") &&
                        isIdentifier(instruction.ARGS.get(2), "::NoneVar")) {
                        // Retain instruction count so jumps and debug lines keep their targets.
                        instructions.set(index, function.new Instruction(Opcode.NOP, List.of()));
                        replaced++;
                    }
                }
                if (replaced != entry.getValue()) {
                    throw new IllegalStateException("Unexpected notification count in " + entry.getKey() + ": " + replaced);
                }
            }
            PexFile.writeScript(file, output);
            PexFile check = PexFile.readScript(output);
            for (String name : MESSAGE_COUNTS.keySet()) {
                List<Pex.Function.Instruction> expected = readList(find(script, name), "INSTRUCTIONS");
                List<Pex.Function.Instruction> actual = readList(find(check.SCRIPTS.getFirst(), name), "INSTRUCTIONS");
                if (actual.size() != expected.size()) {
                    throw new IllegalStateException("Changed instruction count in " + name);
                }
                for (int i = 0; i < actual.size(); i++) {
                    if (!actual.get(i).toString().equals(expected.get(i).toString())) {
                        throw new IllegalStateException("Round-trip mismatch at " + name + " instruction " + i);
                    }
                }
            }
            System.out.println("Verified three automatic withdrawal and addiction messages were muted.");
        } finally {
            Files.deleteIfExists(roundTrip);
        }
    }
}
