Class extends DataClass

Function browse($term : Text; $scope : Text) -> $rows : cs.WorkSelection
	var $q : Text
	$q:="@"+$term+"@"
	$rows:=This.query("title = :1 or creator = :1 or accession = :1 or materials = :1 or place.room = :1 or place.cabinet = :1"; $q)
	Case of
		: ($scope="Holds")
			$rows:=$rows.query("held = true")
		: ($scope="Loans")
			$rows:=$rows.and(ds.Loan.query("stage # :1"; "Returned").work)
		: ($scope="Exposure")
			$rows:=$rows.and(ds.Exposure.all().work)
	End case
	$rows:=$rows.orderBy("accession asc")
