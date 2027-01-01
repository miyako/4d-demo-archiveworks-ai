var $c : cs.Care
var $r : cs.Registry
var $w : cs.WorkEntity
var $d : cs.IssueEntity
var $p; $tests : Object
var $err; $cmd; $snap; $kind : Text
var $count : Integer
$c:=cs.Care.new()
$r:=cs.Registry.new()
$tests:={}
Try
	$err:=SeedMuseum
	$tests.seed:=($err="") & (ds.Work.all().length=120) & (ds.Loan.all().length=18)
	$w:=ds.Work.browse("MM-1001"; "Holds").first()
	$tests.relatedSearch:=(ds.Work.browse("North vault"; "Exposure").length=15)
	TestWindow($tests)
	TestIncoming($tests)
	$p:=Defaults("Register")
	$p.accession:="mm-1001"
	$p.title:="Duplicate"
	$tests.unique:=($c.run("Register"; 0; "A"; $p)="Duplicate accession.")
	$tests.hold:=(Position("Conservation hold"; $c.run("Approve"; $w.ID; "A"; {}))>0)
	$tests.noDisplay:=($c.run("Move"; $w.ID; "A"; {placeID: 4})#"")
	$tests.requiredActor:=($c.run("Move"; $w.ID; ""; {placeID: 2})#"")
	$tests.requiredLocation:=($c.run("Move"; $w.ID; "A"; {placeID: 999})#"")
	$count:=ds.Relocation.all().length
	ds.startTransaction()
	$err:=$c.run("Move"; $w.ID; "A"; {placeID: 2})
	ds.cancelTransaction()
	$tests.rollback:=($err="") & (ds.Relocation.all().length=$count) & (ds.Work.get($w.ID).placeID=1)
	$tests.thresholds:=Not($w.outside(16; 40)) & $w.outside(16; 39)
	$tests.reading:=($c.run("Reading"; $w.ID; "T"; {degrees: 27; humidity: 76})="")
	$tests.move:=($c.run("Move"; $w.ID; "A"; {placeID: 2})="")
	$tests.history:=(ds.Relocation.query("originID = 1 and destinationID = 2 and workID = :1 and actor = 'A' and stamp # ''"; $w.ID).length=1)
	$tests.exposure:=(ds.Exposure.query("reading.placeID = 1 and workID = :1 and reading.humidity = 76"; $w.ID).length=1)
	$tests.noInsurance:=($c.run("Request"; 2; "A"; Defaults("Request"))="") & ($c.run("Approve"; 2; "A"; {})#"")
	For each ($cmd; ["facility"; "insurance"; "packing"; "courier"])
		$p:=Defaults("Evidence")
		If ($cmd="insurance")
			$p.insurance:=0
		Else
			$p[$cmd]:=""
		End if
		$tests[$cmd]:=($c.run("Evidence"; 2; "A"; $p)#"")
	End for each
	For each ($cmd; ["Propose"; "Authorise"; "Treat"])
		If ($cmd="Authorise")
			$tests.officerOnly:=($c.run("Authorise"; $w.ID; "Registrar"; {})#"")
		End if
		$err:=$c.run($cmd; $w.ID; "A. Mori"; Defaults($cmd))
		$tests[$cmd]:=($err="")
	End for each
	$tests.needsAssessment:=($c.run("Release"; $w.ID; "A. Mori"; {})="New clear assessment required.")
	$tests.stillHeld:=($c.run("Approve"; $w.ID; "A"; {})#"")
	For each ($cmd; ["Assess"; "Release"; "Approve"])
		If ($cmd="Release")
			$tests.rejectUnauthorised:=($c.run("Release"; $w.ID; "Registrar"; {})#"") & ds.Work.get($w.ID).held
		End if
		$err:=$c.run($cmd; $w.ID; "A. Mori"; Defaults($cmd))
		$tests[$cmd]:=($err="")
	End for each
	$tests.once:=($c.run("Approve"; $w.ID; "A"; {})#"")
	$w:=ds.Work.get($w.ID)
	For each ($kind; ["Condition"; "History"; "Packing"])
		$d:=$r.issue($w; $kind; "A. Mori")
		$tests[$kind]:=($d#Null)
	End for each
	$snap:=ds.Issue.get(1).snapshot
	$tests.total:=(Position("USD 460"; $snap)>0)
	$tests.amend:=($c.run("Amend"; $w.ID; "A"; {notes: "Updated treatment reference"})="") & (ds.Intervention.query("stage = 'Treat'").first().supplies="B-72 3%")
	$tests.rejectBlankCorrection:=($r.correct(1; "A. Mori"; " ")=Null)
	$d:=$r.correct(1; "A. Mori"; "Revised treatment reference: MM-C-12")
	$tests.fixed:=(ds.Issue.get(1).snapshot=$snap) & ($d.edition=2) & ($d.amends.snapshot=$snap) & (Position("MM-C-12"; $d.snapshot)>0)
	$tests.outgoingDestination:=($c.run("Dispatch"; $w.ID; "A"; {placeID: 3})#"")
	$tests.dispatch:=($c.run("Dispatch"; $w.ID; "A"; Defaults("Dispatch"))="") & (ds.Work.get($w.ID).place.zone="Offsite")
	$tests.receipt:=($c.run("Receive"; $w.ID; "A"; {})="")
	$tests.returnCheck:=($c.run("Return"; $w.ID; "A"; {})#"")
	$tests.returned:=($c.run("Assess"; $w.ID; "A"; Defaults("Assess"))="") & ($c.run("Return"; $w.ID; "A"; {})="") & (ds.Work.get($w.ID).placeID=2)
	$tests.weatherParser:=(cs.Climate.new().parse({current: {temperature_2m: 18; relative_humidity_2m: 41}})#"") & (cs.Climate.new().parse({current: {temperature_2m: 18; relative_humidity_2m: 120}})="")
	File("/PACKAGE/evidence/weather.txt").setText(cs.Climate.new().forecast())
Catch
	$tests.exception:=Last errors
End try
File("/PACKAGE/evidence/acceptance.json").setText(JSON Stringify($tests; *))
QUIT 4D
