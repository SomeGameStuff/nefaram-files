import java.nio.file.*;
import java.lang.reflect.*;
import java.util.*;
import resaver.pex.*;

/** Executes shipped PEX with isolated native mocks; does not simulate Skyrim's
 * scheduler, animation graph, rendering, native DLLs or save migration. */
public class WeaponSupportPexTests {
    static int checks;
    static void check(boolean ok,String msg) {checks++;if(!ok)throw new AssertionError(msg);}
    static String key(Object o){return String.valueOf(o).toLowerCase(Locale.ROOT);}
    static Object field(Object o,String name)throws Exception{Field f=o.getClass().getDeclaredField(name);f.setAccessible(true);return f.get(o);}
    static double num(Object o){return o instanceof Number n?n.doubleValue():0;}
    static boolean bool(Object o){return o!=null&&(!(o instanceof Boolean b)||b)&&(!(o instanceof Number)||num(o)!=0)&&(!(o instanceof List<?> l)||!l.isEmpty());}
    static Object literal(VData v){if(v instanceof VData.Int x)return x.getValue();if(v instanceof VData.Flt x)return(double)x.getValue();if(v instanceof VData.Bool x)return x.getValue();if(v instanceof VData.Str x)return x.getString().toString();return null;}
    record Item(String name,String kind){}
    static class Instance {
        final Map<String,Object> vars=new HashMap<>();final Map<String,String> types=new HashMap<>();
        final Map<String,Pex.Function> funcs=new HashMap<>();
        Instance(Path file)throws Exception{
            Pex p=PexFile.readScript(file).SCRIPTS.get(0);
            for(Object raw:(List<?>)field(p,"VARIABLES")){Pex.Variable v=(Pex.Variable)raw;vars.put(key(v.NAME),literal(v.DATA));types.put(key(v.NAME),key(v.TYPE));}
            for(Object raw:(List<?>)field(p,"STATES"))for(Pex.Function f:((Pex.State)raw).FUNCTIONS)funcs.put(key(f.NAME),f);
        }
    }
    final Instance alias;final Object player=new Object(),controller=new Object();
    final Set<Item> worn=new HashSet<>(),inventory=new HashSet<>();
    final List<Item> supports=new ArrayList<>(),excluded=new ArrayList<>();
    final Set<String> blocks=new HashSet<>();final List<Integer> unequipSlots=new ArrayList<>();
    Item body,right,left;boolean drawn,autoDraw=true,menu,ied=true,controls=true,loaded=true,dead,bleeding,kill,mounted,scene,sex,zaz;
    int sit,draws,displayInitializations,iedCalls;double now=100,timer=-1;
    WeaponSupportPexTests(Path p)throws Exception{alias=new Instance(p);run("OnInit");}
    Object get(Map<String,Object> locals,VData v){if(v instanceof VData.ID id){String n=key(id.getValue());if(n.equals("self"))return alias;return locals.containsKey(n)?locals.get(n):alias.vars.get(n);}return literal(v);}
    void put(Map<String,Object> locals,VData d,Object v){String n=key(((VData.ID)d).getValue());if(n.equals("::nonevar"))return;if(alias.vars.containsKey(n))alias.vars.put(n,v);else locals.put(n,v);}
    Object run(String method,Object...args)throws Exception{
        Pex.Function fn=alias.funcs.get(key(method));if(fn==null)return nativeMethod(alias,method,args);
        Map<String,Object> locals=new HashMap<>();Map<String,String> types=new HashMap<>(alias.types);
        List<?> params=(List<?>)field(fn,"PARAMS"),decls=(List<?>)field(fn,"LOCALS");
        for(int i=0;i<params.size();i++){Object p=params.get(i);String n=key(field(p,"name"));locals.put(n,args[i]);types.put(n,key(field(p,"TYPE")));}
        for(Object p:decls){String n=key(field(p,"name"));locals.put(n,null);types.put(n,key(field(p,"TYPE")));}
        @SuppressWarnings("unchecked") List<Pex.Function.Instruction> code=(List<Pex.Function.Instruction>)field(fn,"INSTRUCTIONS");
        for(int pc=0,steps=0;pc<code.size();){if(++steps>10000)throw new AssertionError("instruction budget "+method);
            var ins=code.get(pc);var a=ins.ARGS;String op=ins.OPCODE.toString();int next=pc+1;
            Object v1=a.size()>1?get(locals,a.get(1)):null,v2=a.size()>2?get(locals,a.get(2)):null;
            switch(op){
                case "NOP"->{}
                case "ASSIGN"->put(locals,a.get(0),v1);
                case "CAST"->{String t=types.getOrDefault(key(((VData.ID)a.get(0)).getValue()),"");Object v=switch(t){case "bool"->bool(v1);case "int"->(int)num(v1);case "float"->num(v1);case "weapon","armor"->v1 instanceof Item i&&i.kind.equals(t)?v1:null;default->v1;};put(locals,a.get(0),v);}
                case "NOT"->put(locals,a.get(0),!bool(v1));
                case "IADD","FADD"->put(locals,a.get(0),num(v1)+num(v2));
                case "CMP_EQ"->put(locals,a.get(0),v1 instanceof Number&&v2 instanceof Number?num(v1)==num(v2):Objects.equals(v1,v2));
                case "CMP_LT"->put(locals,a.get(0),num(v1)<num(v2));
                case "CMP_LE"->put(locals,a.get(0),num(v1)<=num(v2));
                case "CMP_GT"->put(locals,a.get(0),num(v1)>num(v2));
                case "CMP_GE"->put(locals,a.get(0),num(v1)>=num(v2));
                case "JMP"->next=pc+(int)num(get(locals,a.get(0)));
                case "JMPT"->{if(bool(get(locals,a.get(0))))next=pc+(int)num(v1);}
                case "JMPF"->{if(!bool(get(locals,a.get(0))))next=pc+(int)num(v1);}
                case "CALLSTATIC","CALLMETHOD"->{boolean stat=op.equals("CALLSTATIC");String name=((VData.ID)a.get(stat?1:0)).getValue().toString();Object[] actual=new Object[a.size()-4];for(int i=4;i<a.size();i++)actual[i-4]=get(locals,a.get(i));Object value=stat?nativeStatic(((VData.ID)a.get(0)).getValue().toString(),name,actual):nativeMethod(get(locals,a.get(1)),name,actual);put(locals,a.get(2),value);}
                case "ARR_FIND"->{List<?> l=(List<?>)get(locals,a.get(0));int index=-1;for(int i=(int)num(get(locals,a.get(3)));i<l.size();i++)if(Objects.equals(l.get(i),v2)){index=i;break;}put(locals,a.get(1),index);}
                case "ARR_LENGTH"->put(locals,a.get(0),v1==null?0:((List<?>)v1).size());
                case "ARR_GET"->put(locals,a.get(0),((List<?>)v1).get((int)num(v2)));
                case "RETURN"->{return get(locals,a.get(0));}
                default->throw new UnsupportedOperationException(method+" "+ins);
            }pc=next;
        }return null;
    }
    Object nativeStatic(String script,String method,Object[] a){String s=key(script),m=key(method);
        if(s.equals("jsonutil")&&m.equals("formlisttoarray"))return key(a[1]).equals("supportingitems")?supports:excluded;
        if(s.equals("po3_sksefunctions")&&m.equals("getformfromeditorid"))return a[0];
        if(s.equals("miscutil")&&m.equals("fileexists"))return ied;
        if(s.equals("utility")&&m.equals("isinmenumode"))return menu;
        if(s.equals("utility")&&m.equals("getcurrentrealtime"))return now;
        if(s.equals("game")&&(m.equals("ismovementcontrolsenabled")||m.equals("isfightingcontrolsenabled")))return controls;
        if(s.equals("ied")){iedCalls++;check(a[0]==player&&a[1].equals("AHM_Interface.esp"),"IED owner isolation");if(m.equals("addactorblock"))blocks.add((String)a[1]);else if(m.equals("removeactorblock"))blocks.remove(a[1]);else throw new UnsupportedOperationException(m);return null;}
        if(s.equals("debug")&&m.equals("trace"))return null;
        throw new UnsupportedOperationException(s+"."+m);
    }
    Object nativeMethod(Object target,String method,Object...a)throws Exception{String m=key(method);
        if(target==alias){if(alias.funcs.containsKey(m))return run(m,a);return switch(m){case "getactorreference"->player;case "getowningquest"->controller;case "registerforsingleupdate"->{timer=num(a[0]);yield null;}case "unregisterforupdate"->{timer=-1;yield null;}default->throw new UnsupportedOperationException(m);};}
        if(target==controller&&m.equals("initializedisplay")){displayInitializations++;return null;}
        if(target==player)return switch(m){
            case "getwornform"->{check(num(a[0])==4,"only torso slot is automatic support");yield body;}
            case "isequipped"->worn.contains(a[0]);case "is3dloaded"->loaded;case "isdead"->dead;case "isbleedingout"->bleeding;case "isinkillmove"->kill;case "isonmount"->mounted;case "getsitstate"->sit;case "getcurrentscene"->scene?"scene":null;
            case "isinfaction"->key(a[0]).equals("sexlabanimatingfaction")?sex:zaz;
            case "getequippedweapon"->bool(a[0])?left:right;case "isweapondrawn"->drawn;
            case "drawweapon"->{draws++;if(autoDraw)drawn=true;yield null;}
            case "unequipitemex"->{int slot=(int)num(a[1]);check(!bool(a[2]),"unequip never locks future equip");check(inventory.contains(a[0]),"weapon stays owned");unequipSlots.add(slot);if(slot==1&&Objects.equals(right,a[0]))right=null;else if(slot==2&&Objects.equals(left,a[0]))left=null;else throw new AssertionError("wrong slot");yield null;}
            default->throw new UnsupportedOperationException("Actor."+m);
        };
        throw new UnsupportedOperationException("receiver "+target+"."+m);
    }
    void tick()throws Exception{run("OnUpdate");}
    Item weapon(String name){Item i=new Item(name,"weapon");inventory.add(i);return i;}
    Item armor(String name){Item i=new Item(name,"armor");inventory.add(i);return i;}
    void equip(Item w)throws Exception{right=w;run("OnObjectEquipped",w,null);}
    static void suite(Path p)throws Exception{
        WeaponSupportPexTests t=new WeaponSupportPexTests(p);t.tick();check(t.blocks.contains("AHM_Interface.esp"),"naked hides IED displays");
        t.body=t.armor("shirt");t.equip(t.weapon("sword"));t.tick();check(t.right!=null&&t.draws==0&&t.blocks.isEmpty(),"clothed sheathing unchanged");
        t=new WeaponSupportPexTests(p);Item sword=t.weapon("sword");t.menu=true;t.equip(sword);t.tick();t.now+=100;t.tick();check(t.draws==0&&t.right==sword,"inventory menu preserves draw request");t.menu=false;t.tick();check(t.draws==1&&t.drawn&&t.right==sword,"naked equip draws once");t.tick();t.drawn=false;t.tick();check(t.right==null&&t.inventory.contains(sword)&&t.unequipSlots.equals(List.of(1)),"sheathing returns weapon to inventory");
        t=new WeaponSupportPexTests(p);t.body=t.armor("shirt");t.equip(t.weapon("sword"));t.tick();t.body=null;t.run("OnObjectUnequipped",t.armor("shirt"),null);t.tick();check(t.right==null&&t.draws==0,"strip with sheathed weapon unequips without draw");
        t=new WeaponSupportPexTests(p);t.right=t.weapon("sword");t.drawn=true;t.tick();check(t.right!=null,"strip while holding keeps weapon");
        t=new WeaponSupportPexTests(p);t.autoDraw=false;t.equip(t.weapon("bow"));t.tick();t.now+=1;t.tick();check(t.right!=null&&t.draws==2,"draw animation grace includes one bounded retry");t.drawn=true;t.tick();check(!bool(t.alias.vars.get("pendingdraw")),"observed draw completes request");t.drawn=false;t.tick();check(t.right==null,"bow sheath unequips");
        t=new WeaponSupportPexTests(p);t.autoDraw=false;t.equip(t.weapon("crossbow"));t.tick();t.now+=0.6;t.tick();check(t.draws==2&&t.right!=null,"one retry after delayed engine draw");t.now+=5;t.tick();t.tick();check(t.right==null&&t.draws==2,"failed draw times out without loop");
        t=new WeaponSupportPexTests(p);t.right=t.weapon("sword");t.left=t.weapon("dagger");t.run("InitializeWeaponSupport");t.tick();check(t.right==null&&t.left==null&&t.unequipSlots.equals(List.of(1,2)),"dual wield removes both hand slots");
        t=new WeaponSupportPexTests(p);t.right=t.weapon("same-base sword");t.left=t.right;t.run("InitializeWeaponSupport");t.tick();check(t.right==null&&t.left==null&&t.unequipSlots.equals(List.of(1,2)),"identical dual wield handles each hand");
        t=new WeaponSupportPexTests(p);t.left=t.weapon("staff");t.run("InitializeWeaponSupport");t.tick();check(t.left==null&&t.unequipSlots.equals(List.of(2)),"left-hand staff handled");
        t=new WeaponSupportPexTests(p);Item belt=t.armor("belt");t.supports.add(belt);check(!bool(t.run("HasWeaponSupport")),"carried belt provides no support");t.worn.add(belt);check(bool(t.run("HasWeaponSupport")),"equipped whitelist belt supports");t.excluded.add(belt);check(!bool(t.run("HasWeaponSupport")),"explicit exclusion wins");t.body=t.armor("decorative body item");t.excluded.add(t.body);check(!bool(t.run("HasWeaponSupport")),"body exclusions supported");Item fake=t.weapon("fake belt");t.supports.add(fake);t.worn.add(fake);check(!bool(t.run("HasWeaponSupport")),"weapon cannot count as support");
        for(String reason:List.of("scene","sex","zaz","mounted","sit","kill","dead","bleeding","unloaded")){
            t=new WeaponSupportPexTests(p);t.equip(t.weapon("sword"));switch(reason){case "scene"->t.scene=true;case "sex"->t.sex=true;case "zaz"->t.zaz=true;case "mounted"->t.mounted=true;case "sit"->t.sit=3;case "kill"->t.kill=true;case "dead"->t.dead=true;case "bleeding"->t.bleeding=true;case "unloaded"->t.loaded=false;case "controls"->t.controls=false;}
            t.tick();check(t.right!=null&&t.draws==0,"no interference during "+reason);check(!bool(t.alias.vars.get("pendingdraw")),"scripted draw cleared during "+reason);t.scene=t.sex=t.zaz=t.mounted=t.kill=t.dead=t.bleeding=false;t.loaded=t.controls=true;t.sit=0;t.tick();check(t.right==null&&t.draws==0,"safe reconciliation after "+reason);
        }
        t=new WeaponSupportPexTests(p);t.blocks.add("another mod");t.tick();t.run("SetWeaponSupportEnabled",false);check(t.blocks.equals(Set.of("another mod"))&&t.timer==-1,"disable restores only own display block and stops timer");t.run("OnPlayerLoadGame");check(!bool(t.run("IsWeaponSupportEnabled"))&&t.displayInitializations==1,"reload preserves toggle and original display init");t.run("SetWeaponSupportEnabled",true);check(t.timer>0,"re-enable starts enforcement");
        t=new WeaponSupportPexTests(p);t.blocks.add("AHM_Interface.esp");t.run("OnPlayerLoadGame");check(!t.blocks.contains("AHM_Interface.esp"),"reload clears stale own IED block");t.tick();check(t.blocks.contains("AHM_Interface.esp"),"reload reapplies correct block");int calls=t.iedCalls;t.tick();check(t.iedCalls==calls,"stable IED state avoids redundant calls");t.body=t.armor("robe");t.tick();check(t.blocks.isEmpty(),"clothes restore IED displays");
        t=new WeaponSupportPexTests(p);t.ied=false;t.run("InitializeWeaponSupport");int before=t.iedCalls;t.right=t.weapon("sword");t.run("InitializeWeaponSupport");t.tick();check(t.right==null&&t.iedCalls==before,"weapon rule works without optional IED");
        // Real inventory transitions are not instantaneous native operations.
        t=new WeaponSupportPexTests(p);t.menu=true;t.controls=false;Item hatchet=t.weapon("Campfire Stone Hatchet");t.equip(hatchet);t.tick();check(bool(t.alias.vars.get("pendingdraw")),"inventory control lock must retain draw intent");t.menu=false;t.tick();check(t.right==hatchet&&t.draws==0,"closing-menu control lock must not unequip");t.controls=true;t.tick();check(t.right==hatchet&&t.drawn,"inventory hatchet reaches hand after controls recover");
        t=new WeaponSupportPexTests(p);hatchet=t.weapon("Campfire Stone Hatchet");t.run("OnObjectEquipped",hatchet,null);t.tick();check(bool(t.alias.vars.get("pendingdraw")),"temporarily empty hand must retain equip intent");t.right=hatchet;t.tick();check(t.right==hatchet&&t.drawn,"delayed hand assignment draws hatchet");
        t=new WeaponSupportPexTests(p);hatchet=t.weapon("Campfire Stone Hatchet");t.right=hatchet;t.tick();check(t.right==hatchet&&t.drawn,"poll before equip event must draw new weapon");t.run("OnObjectEquipped",hatchet,null);t.tick();t.drawn=false;t.tick();check(t.right==null,"late equip event does not defeat later sheath");
        t=new WeaponSupportPexTests(p);t.autoDraw=false;t.equip(t.weapon("delayed draw hatchet"));t.tick();t.now+=0.6;t.autoDraw=true;t.tick();check(t.drawn&&t.right!=null&&t.draws==2,"single native draw retry recovers hand transition");t.tick();t.drawn=false;t.tick();check(t.right==null&&t.draws==2,"sheath after retry returns weapon without redrawing");
        t=new WeaponSupportPexTests(p);hatchet=t.weapon("cancelled equip");t.run("OnObjectEquipped",hatchet,null);t.tick();t.now+=4;t.tick();check(!bool(t.alias.vars.get("pendingdraw"))&&t.draws==0,"cancelled equip expires without inventing a weapon");
        System.out.println("PASS: "+checks+" compiled-PEX assertions; engine playtest pending.");
    }
    public static void main(String[] args)throws Exception{suite(Path.of(args[0]));}
}
