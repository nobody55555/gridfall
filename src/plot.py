import io, sys, re
from pathlib import Path
from rich.console import Console, Group
from rich.panel import Panel
from rich.table import Table
from rich.text import Text
from rich.theme import Theme

root=Path(sys.argv[1])
pal=dict(sea="#53dbce",sky="#62bcff",gold="#ffc56b",up="#6ad6a2",down="#ff7185",
         muted="#91a4bf",body="#dde7f8",violet="#c0a0ff",focus="bold #152436 on #ffcb70",
         key="bold #60e5d8 on #203944")
theme=Theme(pal)
locales={}
for row in (root/"dictionary").read_text().splitlines():
    _,key,*values=row.split("\t")
    locales[key]=values
def tr(key): return locales[key][column-3]
def markup(s):
    s=re.sub(r"~([0-7 #.]+)~",lambda m:m[1].translate(str.maketrans("01234567#.","▁▂▃▄▅▆▇█▰▱")),s)
    if colors!="off":
        s=re.sub(r"\[([A-Z0-9?]|Enter)\]",r"[key] \1 [/]",s)
    return Text.from_markup(s,style="body",emoji=False)
def frames():
    content=(root/"screen").read_text().rstrip("\n").split("\n! ")
    groups=[]
    for section in content[0].lstrip("@").split("\n@"):
        header,*lines=section.splitlines()
        color,title,sub=header.split("|",2)
        texts=[markup(x) for x in lines]
        if title.startswith("GRIDFALL") and "   " in lines[0] and tr("end") not in lines[0]:
            texts[0].stylize("bold #101827 on "+pal[color],0,texts[0].plain.index("   "))
        groups.append(Panel(Group(*texts),title=Text(" "+title+" ",style="bold "+pal[color]),
            subtitle=Text(" "+sub+" ",style="muted") if sub else None,title_align="left",
            subtitle_align="right",border_style=color,padding=(0,1)))
    return Group(*groups,*(markup(x) for x in content[-1].splitlines()))
def sidebar(width,available):
    rows=[x.split("\t") for x in (root/"state").read_text().splitlines()][-min(52,width-5):]
    head,*options=[line.split() for line in (root/"outlook").read_text().splitlines()]
    axis=head[0]
    def compare(index,color,h):
        # During the first seven turns the sidebar compares real alternatives.
        # Once enough closes exist it switches to price and drift history.
        series=[(selected=="1",label,float(values[index])) for selected,label,*values in options]
        peak=max(x for _,_,x in series) or 1
        stride=2 if h>=len(series)*2-1 else 1
        lines=[]
        for selected,label,value in series:
            length=round((width-22)*value/peak)
            line=Text()
            line.append(f"{'>' if selected else ' '}{label:>5}  ",style="focus" if selected else "muted")
            line.append(" " + "█"*length,color if not selected else "body")
            line.append("░"*(width-22-length),"#35475f")
            line.append(f" {value:7.3f}","body" if selected else color)
            lines.append(line)
        padded=Text("\n"*stride).join(lines)
        blank=h-1-(len(lines)-1)*stride
        out=Text("\n"*(blank//2))
        out.append(padded)
        out.append("\n"*(blank-blank//2))
        return out
    def plot(field,name,color,index,h):
        v=[float(row[field]) for row in rows]; lo,hi=min(v),max(v)
        out=Text()
        if options:
            out=compare(index,color,h)
            subtitle=("UBI" if axis=="ubi" else tr(axis))+"  /  "+tr("plan")+"*"
        else:
            for y in reversed(range(h)):
                shade="#"+"".join(f"{int(b*(0.43+y*0.56/(h-1))):02x}" for b in bytes.fromhex(pal[color][1:]))
                for i,x in enumerate(v):
                    level=(x-lo)/(hi-lo) if hi!=lo else .5
                    b=max(0,min(8,1+round(level*(h*8-1))-8*y))
                    out.append(" ▁▂▃▄▅▆▇█"[b],"body" if i==len(v)-1 else color if b<8 else shade)
                if y:out.append("\n")
            subtitle=f"{lo:.3f} – {hi:.3f}  /  {len(v)} W"
        return Panel(out,title=f"{name}   {v[-1]:.3f}",subtitle=subtitle,border_style=color,title_align="left")
    h,extra=divmod(max(21,available)-6,3)
    return Group(plot(16,"PFh","sky",0,h+(extra>0)),
                 plot(17,"MWh","gold",1,h+(extra>1)),
                 plot(7,tr("drift")+" %","down",2,h))

print("ready",flush=True)
for request in sys.stdin:
    page,width,colors,height,column=request.split()
    width,height,column=map(int,(width,height,column))
    buf=io.StringIO()
    con=Console(file=buf,width=width,force_terminal=True,highlight=False,theme=theme,
                color_system=None if colors=="off" else colors,legacy_windows=False)
    board=frames()
    if page=="panel" and width>=114 and (root/"outlook").is_file():
        right=min(58,width-79)
        grid=Table.grid(padding=(0,1),expand=True)
        grid.add_column(ratio=1); grid.add_column(width=right)
        used=len(con.render_lines(board,con.options.update(width=width-right-1),pad=False))
        grid.add_row(board,sidebar(right,min(height-1,used))); board=grid
    con.print(board,overflow="crop",no_wrap=True)
    sys.stdout.write(buf.getvalue().rstrip("\n")+"\0");sys.stdout.flush()
