#DECLARE($cmd : Text) -> $p : Object
$p:={}
Case of
	: ($cmd="Register")
		$p:={accession: ""; title: ""; creator: "Unknown"; materials: "Stoneware"; dimensions: "23 x 15 cm"; provenance: "Museum gift"; rights: "Study only"; handling: "Two hands"; placeID: 1; lowRH: 40; highRH: 60; lowC: 16; highC: 24}
	: ($cmd="Assess")
		$p:={severity: 1; observation: "Glaze secure; no fresh losses"; actionNeeded: "Safe for padded travel"; attachment: ""}
	: ($cmd="Propose")
		$p:={steps: "Secure lifting glaze"; supplies: "B-72"; risk: "Surface gloss"; estimated: 460}
	: ($cmd="Treat")
		$p:={notes: "Consolidated rim under magnification"; supplies: "B-72 3%"; climate: "20 C / 52% RH"}
	: ($cmd="Amend")
		$p:={notes: ""}
	: ($cmd="Request")
		$p:={partner: "East Bay Museum"; direction: "Outgoing"}
	: ($cmd="Evidence")
		$p:={facility: "Approved FR-22"; insurance: 48000; courier: "N. Ito / climate van"; packing: "Double case with inert foam"}
	: ($cmd="Dispatch")
		$p:={placeID: 5}
	: ($cmd="Move")
		$p:={placeID: 2}
	: ($cmd="Reading")
		$p:={degrees: 20; humidity: 52; durationSeconds: 0; endedSecondsAgo: 0}
End case
