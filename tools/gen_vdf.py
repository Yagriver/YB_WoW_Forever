# Generates the Steam Input layout. Syntax checked against real Steam-written layouts (RetroDECK)
# and the sc-controller VDF parser: binding = "command, label, icon, colors".
import sys
T="\t"
def kv(k,v,n): return f'{T*n}"{k}"{T*2}"{v}"\n'
def block(name, inner, n): return f'{T*n}"{name}"\n{T*n}{{\n{inner}{T*n}}}\n'
def keys(ks, label, icon=""): return [f"key_press {k}, {label}, {icon}, " for k in ks]
def act(bindings, kind="Full_Press", settings=None):
    inner=block("bindings","".join(kv("binding",b,7) for b in bindings),6)
    if settings: inner+=block("settings","".join(kv(k,v,7) for k,v in settings.items()),6)
    return block(kind, inner, 5)
def inp(name, acts): return block(name, block("activators","".join(acts),4),3)
def group(gid, mode, name, inputs, settings=None):
    inner=kv("id",gid,2)+kv("mode",mode,2)+kv("name",name,2)+kv("description","",2)
    inner+=block("inputs","".join(inputs),2)
    if settings: inner+=block("settings","".join(kv(k,v,3) for k,v in settings.items()),2)
    return block("group",inner,1)
def xi(b,label=""): return [f"xinput_button {b}, {label}, , "]
INT={"interruptable":"1"}
def LP(ms): return {"long_press_time":str(ms)}

# v7: the four back buttons send one plain key each and Controller Forever does the rest (its own
# layers with L2 / R2 / L1 / R1 and its own long press). Steam's names: *_upper = L4 / R4, the others L5 / R5.
BACK = {"button_back_left_upper": ("F9", "L4"), "button_back_right_upper": ("F10", "R4"),
        "button_back_left": ("F11", "L5"), "button_back_right": ("F8", "R5")}
def switches(gid, name, town):
    other = 1 if town else 2      # change_preset counts from 1: 1 = Combat (Default), 2 = Town
    ins = [
      inp("button_escape",[act(xi("START"))]),
      inp("button_menu",[act(xi("SELECT"),settings=INT),
          act([f"controller_action change_preset {other} 0 1, {'Combat set' if town else 'Town set'}, , "],"Long_Press",LP(600))]),
      inp("left_bumper",[act(xi("SHOULDER_LEFT"))]),
      inp("right_bumper",[act(xi("SHOULDER_RIGHT"))]),
    ]
    for src, (k, nm) in BACK.items():
        if town and src in ("button_back_left_upper", "button_back_left"):
            # Town: holding L4 / L5 is Shift / Ctrl (for Shift / Ctrl + click); a tap still sends its key
            mod = "LEFT_SHIFT" if src == "button_back_left_upper" else "LEFT_CONTROL"
            ins.append(inp(src,[act(keys([k],f"{nm} (Controller Forever)"),settings=INT),
                act(keys([mod],f"{'Shift' if mod == 'LEFT_SHIFT' else 'Ctrl'} (hold)"),"Long_Press",LP(250))]))
        else:
            ins.append(inp(src,[act(keys([k],f"{nm} (Controller Forever)"))]))
    return group(gid,"switches",name,ins)

def menu(gid, mode, name, items, extra=None):
    st={"touchmenu_button_fire_type":"0","touch_menu_show_labels":"1","touch_menu_haptic":"1"}
    if extra: st.update(extra)
    return group(gid,mode,name,[inp(f"touch_menu_button_{i}",[act(keys(k,l,ic))]) for i,(k,l,ic) in enumerate(items)],st)

G=[]
G.append(group(0,"four_buttons","ABXY (native)",[inp(f"button_{b}",[act(xi(b))]) for b in "ABXY"]))
G.append(switches(1,"Buttons - Combat set",False))
G.append(group(2,"scrollwheel","Left pad: scroll, click = right mouse",[
    inp("scroll_clockwise",[act(["mouse_wheel SCROLL_DOWN, , , "])]),
    inp("scroll_counterclockwise",[act(["mouse_wheel SCROLL_UP, , , "])]),
    inp("click",[act(["mouse_button RIGHT, Right click, , "])])]))
G.append(group(3,"absolute_mouse","Right pad: mouse, click = left mouse",[inp("click",[act(["mouse_button LEFT, Left click, , "])])]))
G.append(group(4,"joystick_move","Left stick (native)",[inp("click",[act(xi("JOYSTICK_LEFT"))])]))
G.append(group(5,"joystick_move","Right stick (native camera)",[inp("click",[act(xi("JOYSTICK_RIGHT"))])]))
G.append(group(6,"dpad","D-pad (native)",[inp(f"dpad_{d}",[act(xi(x))]) for d,x in
    [("north","DPAD_UP"),("south","DPAD_DOWN"),("east","DPAD_RIGHT"),("west","DPAD_LEFT")]]))
# L2 stays the native analog trigger; pulling it (soft or full) also turns the left pad into the party picker
MS=["mode_shift left_trackpad 10, Party picker, , "]
G.append(group(7,"trigger","L2 (native) + party picker on left pad",[inp("click",[act(MS)]),inp("edge",[act(MS)])],{"output_trigger":"1"}))
# R2 the same way: the native analog trigger, and while pulled the right pad is the emergency wheel
MS2=["mode_shift right_trackpad 12, Emergencies, , "]
G.append(group(8,"trigger","R2 (native) + emergencies on right pad",[inp("click",[act(MS2)]),inp("edge",[act(MS2)])],{"output_trigger":"2"}))
G.append(menu(10,"radial_menu","L2 + left pad: party picker",[
    (["LEFT_CONTROL","LEFT_SHIFT","1"],"Me","yb_me.png"),
    (["LEFT_CONTROL","LEFT_SHIFT","2"],"Party 1","yb_p1.png"),
    (["LEFT_CONTROL","LEFT_SHIFT","3"],"Party 2","yb_p2.png"),
    (["LEFT_CONTROL","LEFT_SHIFT","4"],"Party 3","yb_p3.png"),
    (["LEFT_CONTROL","LEFT_SHIFT","5"],"Party 4","yb_p4.png")]))
# Never F8-F11 here, with any modifier: those keys are the back buttons' (Controller Forever takes them all)
G.append(menu(12,"radial_menu","R2 + right pad: emergencies",[
    (["LEFT_CONTROL","F1"],"Innervate","yb_innervate.png"),
    (["LEFT_CONTROL","F5"],"Rebirth","yb_rebirth.png"),
    (["LEFT_CONTROL","F2"],"Barkskin","yb_barkskin.png"),
    (["LEFT_CONTROL","F4"],"Tranquility","yb_tranquility.png"),
    (["LEFT_CONTROL","LEFT_SHIFT","F1"],"Frenzied Regen","yb_frenzied.png"),
    (["LEFT_CONTROL","F12"],"Heal me","yb_heal_me.png"),
    (["LEFT_CONTROL","F7"],"Abolish Poison","yb_poison.png"),
    (["LEFT_CONTROL","F6"],"Remove Curse","yb_curse.png"),
    (["LEFT_CONTROL","F3"],"Nature's Grasp","yb_natures_grasp.png")]))
G.append(switches(17,"Buttons - Town set",True))

def preset(pid,name,binds): return block("preset",kv("id",pid,2)+kv("name",name,2)+block("group_source_bindings","".join(kv(g,s,3) for g,s in binds),2),1)
base=lambda sw:[(0,"button_diamond active"),(sw,"switch active"),(2,"left_trackpad active"),(3,"right_trackpad active"),
    (4,"joystick active"),(5,"right_joystick active"),(6,"dpad active"),(7,"left_trigger active"),(8,"right_trigger active"),
    (10,"left_trackpad active modeshift"),(12,"right_trackpad active modeshift")]
P=preset(0,"Default",base(1))+preset(1,"Preset_1000001",base(17))

def aset(key,title,extra=""): return block(key,kv("title",title,3)+kv("legacy_set","1",3)+extra,2)
head=(kv("version","3",1)+kv("revision","1",1)+kv("title","WoW Forever - Druid (Yagriver) v7",1)
 +kv("description","Native gamepad. Back buttons = keys for Controller Forever (L4 F9, R4 F10, L5 F11, R5 F8): forms, long press and its L2 / R2 / L1 / R1 layers. L2 + left pad = party picker, R2 + right pad = emergency wheel, Town set (hold Select).",1)
 +kv("creator","Yagriver",1)+kv("progenitor","",1)+kv("url","",1)+kv("export_type","personal_local",1)
 +kv("controller_type","controller_neptune",1)+kv("major_revision","0",1)+kv("minor_revision","0",1)+kv("Timestamp","1765843200",1))
actions=block("actions",aset("Default","Combat")+aset("Preset_1000001","Town"),1)
tail=block("settings",kv("left_trackpad_mode","0",2)+kv("right_trackpad_mode","0",2),1)
open(sys.argv[1],"w").write(block("controller_mappings",head+actions+"".join(G)+P+tail,0))
