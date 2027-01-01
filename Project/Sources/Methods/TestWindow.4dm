#DECLARE($tests : Object)
var $c : cs.Care
var $w : cs.WorkEntity
var $start : Real
var $err : Text
var $r : cs.ReadingEntity
$c:=cs.Care.new()
ds.startTransaction()
$w:=ds.Work.get(3)
$start:=$c.seconds("2025-04-12 10:00:00")
$w.registeredAt:=$start-3600
$err:=$c.put($w)
$err:=$err+$c.move($w; 1; "Technician"; "2025-04-12 10:00:00"; False)
$err:=$err+$c.move($w; 2; "Technician"; "2025-04-12 10:10:00"; False)
$tests.boundaryArrival:=Not($w.occupied(1; $start-60; $start)) & $w.occupied(1; $start; $start+1)
$tests.boundaryDeparture:=$w.occupied(1; $start+599; $start+600) & Not($w.occupied(1; $start+600; $start+601))
$tests.beforeRegistration:=Not($w.occupied(3; $start-4000; $start-3600))
$err:=$err+$c.move($w; 1; "Technician"; "2025-04-12 10:12:00"; False)
$err:=$err+$c.move($w; 2; "Technician"; "2025-04-12 10:13:00"; False)
$err:=$err+$c.measure(1; {degrees: 35; humidity: 50; durationSeconds: 900; endedSecondsAgo: 60}; "Technician"; "2025-04-12 10:15:00")
$r:=ds.Reading.all().orderBy("ID desc").first()
$tests.windowMembership:=($err="") & ($r.windowStart=($start-60)) & ($r.windowEnd=($start+840)) & (ds.Exposure.query("readingID = :1 and workID = 3"; $r.ID).length=1)
$tests.absentBetweenVisits:=Not($w.occupied(1; $start+600; $start+720))
$tests.invalidDuration:=($c.measure(1; {degrees: 35; humidity: 50; durationSeconds: -1}; "Technician"; "2025-04-12 10:15:00")#"")
ds.cancelTransaction()
