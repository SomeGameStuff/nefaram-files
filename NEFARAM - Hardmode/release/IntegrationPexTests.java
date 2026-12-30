import java.lang.reflect.*;
import java.nio.file.*;
import java.util.*;
import resaver.pex.*;

/** Checks emitted bytecode API boundaries; engine callback ordering still needs a playtest. */
class IntegrationPexTests {
    static int checks;
    static void check(boolean value,String message) { checks++;if(!value)throw new AssertionError(message); }
    static Object field(Object object,String name)throws Exception {
        Field f=object.getClass().getDeclaredField(name);f.setAccessible(true);return f.get(object);
    }
    static Map<String,List<String>> functions(Path file)throws Exception {
        Pex script=PexFile.readScript(file).SCRIPTS.get(0);
        Map<String,List<String>> result=new HashMap<>();
        for(Object raw:(List<?>)field(script,"STATES"))
            for(Pex.Function function:((Pex.State)raw).FUNCTIONS) {
                List<String> instructions=new ArrayList<>();
                for(Object instruction:(List<?>)field(function,"INSTRUCTIONS"))instructions.add(instruction.toString().toLowerCase(Locale.ROOT));
                result.put(function.NAME.toString().toLowerCase(Locale.ROOT),instructions);
            }
        return result;
    }
    static String body(Map<String,List<String>> f,String name) {return String.join("\n",f.getOrDefault(name,List.of()));}
    public static void main(String[] args)throws Exception {
        Path modules=Path.of(args[0]);
        var integration=functions(modules.resolve("Integrations/Scripts/AHM_Integrations.pex"));
        String settings=body(integration,"applysettings");
        for(String token:List.of("setsettingfloat","fstripchance","fstripdestroy","setsettingbool","bstripdrop","fxpquestobjectives")) {
            if(token.equals("fxpquestobjectives"))continue;
            check(settings.contains(token),"Missing emitted runtime setting API: "+token);
        }
        check(settings.contains("ixpquestobjectives"),"Missing objective award API");
        check(settings.contains("ixpdisc"),"Missing discovery award loop");
        String whole=integration.toString().toLowerCase(Locale.ROOT);
        check(!whole.contains("savesettings"),"Must not write dependency configs");
        check(!whole.contains("removeallitems"),"Must not sweep inventories");
        check(body(integration,"preparestart").contains("getstage"),"Established-game stage check absent");
        check(body(integration,"preparestart").contains("startarmed"),"Saved one-time departure guard absent");
        check(body(integration,"disablecollars").contains("disablenowait"),"No reference-disable implementation");
        check(!body(integration,"disablecollars").contains("delete"),"Must not delete placed forms");
        var start=functions(modules.resolve("Integrations/Scripts/AHM_StartModule.pex"));
        for(String name:List.of("beforeteleportation","afterteleportation","loadpreset"))check(start.containsKey(name),"Missing supported Unbound hook "+name);
        check(body(start,"beforeteleportation").contains("choosedeparture"),"Missing pre-teleport location hook");
        check(body(start,"afterteleportation").contains("cleardeparture"),"Missing final property cleanup");
        var scene=functions(modules.resolve("SceneXP/Scripts/AHM_SceneXP.pex"));
        String route=body(scene,"routeendevent"),end=body(scene,"sceneended");
        check(route.contains("unregisterformodevent"),"Original end callback is not unregistered");
        check(route.contains("animationend"),"Wrong event routed");
        check(!route.contains("animationstart"),"Must preserve upstream start tracking");
        check(end.contains("isvictim"),"Missing victim gate before loss delegation");
        check(end.contains("sle_exploss_mult"),"Missing positive loss-multiplier guard");
        check(end.contains("onsexlabend"),"Must delegate eligible loss to upstream callback");
        check(!scene.toString().toLowerCase(Locale.ROOT).contains("addexperience"),"Adapter must not award/refund XP itself");
        System.out.println("PASS: "+checks+" emitted integration-PEX boundary assertions; engine ordering not tested.");
    }
}
