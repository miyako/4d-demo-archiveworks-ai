"""Generate native forms, not runtime UI. Edit geometry and bindings here."""
import json
from pathlib import Path

forms=Path("Project/Sources/Forms")
objects={}
def add(name,kind,x,y,w,h,**props):
    objects[name]=dict(type=kind,left=x,top=y,width=w,height=h,**props)
def label(name,text,x,y,w,size=13,color="#1D393B",h=26):
    add(name,"text",x,y,w,h,text=text,fontSize=size,stroke=color,fontFamily="Georgia" if size>=22 else "Helvetica Neue")
def value(name,x,y,w,h=28,size=14,edit=False,**props):
    add(name,"input",x,y,w,h,dataSource="Form."+name,enterable=edit,fontSize=size,
        borderStyle="system" if edit else "none",fill="transparent",**props)
def button(name,text,x,y,w):
    add(name,"button",x,y,w,29,text=text,events=["onClick"],method="DeskClick")
def save(name,w,h,method=None):
    path=forms/name
    path.mkdir(exist_ok=True,parents=True)
    data=dict(width=w,height=h,pages=[None,dict(objects=objects)],windowTitle="ArchiveWorks   /   Meridian Museum")
    if method:
        data.update(method=method,events=["onLoad","onCloseBox","onSelectionChange"])
    (path/"form.4DForm").write_text(json.dumps(data,indent=2,ensure_ascii=False)+"\n")
    objects.clear()

add("paper","rectangle",0,0,1140,734,fill="#F4F1E9",stroke="transparent")
add("mast","rectangle",0,0,1140,86,fill="#153D40",stroke="transparent")
label("brand","ArchiveWorks",24,14,300,32,"#FFFFFF",46)
label("museum","M E R I D I A N    /    C O L L E C T I O N S     C A R E",26,58,366,10,"#C4DDD1")
for n,k in enumerate(["Collection","Holds","Loans","Exposure"]):
    x=462+n*164
    value("total"+str(n),x+8,6,142,36,24,stroke="#FFFFFF")
    button(k,k,x,44,148)
value("term",24,105,244,29,14,True,placeholder="Title, artist, material or room")
button("Search","Search",272,105,80)
button("Save","Save view",354,105,98)
add("results","listbox",24,150,426,446,listboxType="collection",dataSource="Form.rows",
    currentItemSource="Form.selected",events=["onSelectionChange"],rowHeight="32px",
    columns=[dict(name=k,dataSource="This."+k,width=w,enterable=False,header=dict(name=k+"Head",text=h),truncateMode="none")
             for k,w,h in [("accession",112,"Accession"),("title",196,"Object"),("materials",108,"Material")]])
value("summary",24,605,420)
for n,k in enumerate(["Register","Places","Guide","Theme"]):
    button(k,k,22+n*107,640,105)
value("heading",482,103,628,42,26)
value("identity",482,150,628,82,14,multiline="yes")
add("ribbon","rectangle",478,238,636,43,fill="#DCAD6A",stroke="transparent")
value("gate",490,247,614,27,14,stroke="#202A2B")
for row,items in enumerate([["Assess","Propose","Authorise","Treat","Release","Amend"],["Request","Evidence","Approve","Dispatch","Receive","Return"],["Move","Reading","Weather","History","Condition","Packing"]]):
    for col,k in enumerate(items):
        button(k,k,476+col*107,296+35*row,106)
value("journal",482,412,630,212,14,multiline="yes",verticalScrollbar="automatic")
button("Reprint","Reprint",476,640,100)
button("Correct","Correct issue",580,640,135)
value("actor",725,640,155,29,14,True,placeholder="Responsible person")
button("Recall","Recall view",888,640,116)
button("Accent","Accent",1008,640,104)
value("feedback",24,686,1090,34,14)
save("Desk",1140,734,"DeskEvent")

label("brand","MERIDIAN    /    MUSEUM                                         ARCHIVEWORKS     •     REGISTRY",26,24,490,11)
value("reportTitle",26,69,484,54,26,stroke="#174744")
value("ref",26,129,480,40,13,stroke="#965220")
value("body",26,180,486,504,12,multiline="yes",stroke="#192D30")
value("folio",26,693,484,35,11,stroke="#174744")
save("Sheet",540,744)
