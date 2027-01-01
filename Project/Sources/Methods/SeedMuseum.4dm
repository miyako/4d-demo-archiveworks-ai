#DECLARE -> $error : Text
var $k; $index : Integer
var $rooms; $titles; $media; $makers; $zones; $commands : Collection
var $p : Object
var $place : cs.PlaceEntity
var $officer : cs.OfficerEntity
var $w : cs.WorkEntity
var $care : cs.Care
var $cmd : Text
If (ds.Officer.all().length=0)
	$officer:=ds.Officer.new()
	$officer.displayName:="A. Mori"
	$officer.canRelease:=True
	$error:=cs.Care.new().put($officer)
	If ($error#"")
		return $error
	End if
End if
If (ds.Place.all().length>0)
	return ""
End if
$care:=cs.Care.new()
$rooms:=["North vault"; "Studio"; "Paper store"; "East hall"; "East Bay Museum"; "Textile store"]
$zones:=["Storage"; "Lab"; "Storage"; "Display"; "Offsite"; "Storage"]
$titles:=["Tide vessel"; "Reed screen"; "Cloud study"; "Winter robe"; "Heron mirror"; "Garden tile"; "Blue estuary"; "Lantern frame"]
$media:=["Stoneware"; "Bamboo"; "Ink"; "Silk"; "Bronze"; "Porcelain"; "Woodblock"; "Cedar"]
$makers:=["K. Hara"; "Uji workshop"; "F. Lin"; "Unknown"; "K. Lee"; "East kiln"; "A. Sato"; "M. Kato"]
ds.startTransaction()
Try
	For ($k; 1; 6)
		$place:=ds.Place.new()
		$place.fromObject({room: $rooms[$k-1]; cabinet: "C0"+String($k); shelf: "02"; mount: "M"+String(10+$k); zone: $zones[$k-1]})
		$error:=$care.put($place)
		If ($error#"")
			break
		End if
	End for
	For ($k; 1; 120)
		If ($error#"")
			break
		End if
		$index:=($k-1)%8
		$p:=Defaults("Register")
		$p.accession:="MM-"+String(1000+$k)
		$p.title:=$titles[$index]+"   /   "+String(1+(($k-1)\8))
		$p.materials:=$media[$index]
		$p.creator:=$makers[$index]
		$p.placeID:=[1; 2; 3; 6; 4; 1; 3; 2][$index]
		$p.highRH:=55+($k%8)
		$p.provenance:="Aoki bequest "+String(1980+($k%42))
		$p.dimensions:=String(21+($k%24))+" × "+String(15+($k%13))+" cm"
		$error:=$care.register($p)
		If ($error#"")
			break
		End if
		$w:=ds.Work.query("accession = :1"; $p.accession).first()
		$commands:=["Assess"]
		If (($k=1) | (($k%7)=0))
			$commands.push("Request"; "Evidence")
		End if
		If (($k%21)=0)
			$commands.push("Approve"; "Dispatch"; "Receive"; "Assess"; "Return")
		End if
		For each ($cmd; $commands)
			$p:=Defaults($cmd)
			If (($cmd="Assess") & (($k=1) | (($k%11)=0)))
				$p:={severity: 4; observation: "Active surface loss"; actionNeeded: "Stabilise before travel"; attachment: "Survey / "+$w.accession}
			End if
			$error:=$care.run($cmd; $w.ID; "S. Park"; $p)
			If ($error#"")
				break
			End if
		End for each
	End for
	If ($error="")
		$error:=$care.measure(1; {degrees: 20; humidity: 59}; "T. Lin"; Substring(String(Current date; ISO date); 1; 10)+" 09:10")
	End if
Catch
	$error:="Seed "+String($k)+" "+$cmd+" "+JSON Stringify(Last errors)
End try
If ($error="")
	ds.validateTransaction()
Else
	ds.cancelTransaction()
End if
