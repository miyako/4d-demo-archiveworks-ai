"""Build the initial catalog. Preserve column order to preserve UUIDs."""
from pathlib import Path
from xml.etree.ElementTree import Element, SubElement as add, indent, tostring

model = {
    "Place":"room cabinet shelf mount zone",
    "Work":"accession title creator materials dimensions provenance rights handling place:Place lowRH:r highRH:r lowC:r highC:r held:b registeredAt:r",
    "Relocation":"work:Work origin:Place destination:Place actor stamp movedAt:r",
    "Assessment":"work:Work severity:i observation actionNeeded attachment actor stamp examined:d",
    "Treatment":"work:Work baseline:Assessment steps supplies risk estimated:r actor stamp",
    "Intervention":"treatment:Treatment stage actor stamp notes supplies climate conditionRef:Assessment",
    "Reading":"place:Place degrees:r humidity:r actor stamp windowStart:r windowEnd:r",
    "Exposure":"reading:Reading work:Work limits",
    "Loan":"work:Work partner direction stage facility insurance:r courier packing home:Place",
    "LoanEvent":"loan:Loan stage actor stamp notes assessmentNo:i",
    "Issue":"work:Work category edition:i stamp actor snapshot amends:Issue?",
    "Officer":"displayName canRelease:b",
}
root=Element("base", name="ArchiveWorks", uuid="B"+"0"*31, collation_locale="en-gb")
add(root,"schema",name="DEFAULT_SCHEMA")
def uid(prefix,table,column=0):
    return f"{prefix}{list(model).index(table)+1:03}{column:04}".ljust(32,"0")
def ref(node,t,j,name):
    field=add(node,"field_ref",uuid=uid("F",t,j),name=name)
    add(field,"table_ref",uuid=uid("A",t),name=t)
links=[]
indexes=[]
layout={}
for n,(table,fields) in enumerate(model.items(),1):
    node=add(root,"table",name=table,uuid=uid("A",table),id=str(n))
    layout[table]={"left":30+(n-1)%4*260,"top":30+(n-1)//4*390,"width":212,"height":344}
    for j,token in enumerate(("ID:i "+fields).split(),1):
        key,_,kind=token.partition(":")
        optional=kind.endswith("?")
        kind=kind.rstrip("?")
        attrs={"name":key,"uuid":uid("F",table,j),"id":str(j),"type":str(dict(i=4,r=6,b=1,d=8).get(kind,4 if kind in model else 14))}
        if j==1 or key=="accession":
            attrs.update(unique="true",not_null="true")
            if j==1:
                attrs.update(autosequence="true")
            else:
                attrs.update(type="10",limiting_length="80")
            indexes.append((table,j,key,True))
        if kind in model:
            attrs.update(name=key+"ID",not_null="false" if optional else "true")
            links.append((table,j,key,kind))
            indexes.append((table,j,key+"ID",False))
        add(node,"field",**attrs)
    add(node,"primary_key",field_name="ID",field_uuid=uid("F",table,1))
for t,j,k,d in links:
    node=add(root,"relation",name_Nto1=k,name_1toN=t.lower()+"sBy"+k.title(),uuid=uid("D",t,j),auto_load_Nto1="false",auto_load_1toN="false",integrity="reject",state="1")
    ref(add(node,"related_field",kind="source"),t,j,k+"ID")
    ref(add(node,"related_field",kind="destination"),d,1,"ID")
for t,j,k,unique in indexes:
    ref(add(root,"index",kind="regular",unique_keys=str(unique).lower(),uuid=uid("C",t,j),type="7"),t,j,k)
add(add(root,"base_extra"),"journal_file",journal_file_enabled="false")
indent(root)
path=Path("Project/Sources")
path.mkdir(exist_ok=True)
(path/"catalog.4DCatalog").write_text('<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE base SYSTEM "http://www.4d.com/dtd/2007/base.dtd">\n'+tostring(root,encoding="unicode")+"\n")
