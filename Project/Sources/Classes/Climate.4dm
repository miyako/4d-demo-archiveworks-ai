Function parse($data : Object) -> $text : Text
	var $c : Object
	$c:=$data.current
	If ($c=Null)
		return ""
	End if
	If ((Value type($c.temperature_2m)#Is real) | (Value type($c.relative_humidity_2m)#Is real))
		return ""
	End if
	If (($c.temperature_2m< -90) | ($c.temperature_2m>65) | ($c.relative_humidity_2m<0) | ($c.relative_humidity_2m>100))
		return ""
	End if
	$text:="Tokyo loading dock · Open-Meteo   /   "+String($c.temperature_2m)+" °C   "+String($c.relative_humidity_2m)+" % RH"

Function forecast() -> $text : Text
	var $req : 4D.HTTPRequest
	var $cache : 4D.File
	var $saved : Object
	var $now : Real
	var $url : Text
	$url:="https://api.open-meteo.com/v1/forecast?latitude=35.71&longitude=139.77&current=temperature_2m,relative_humidity_2m"
	$cache:=Folder(fk user preferences folder).file("MeridianWeather.json")
	$now:=(Current date-!2000-01-01!)*86400+Num(Current time)
	$text:="Outside weather unavailable. Use an instrument for storage readings."
	Try
		If ($cache.exists)
			$saved:=JSON Parse($cache.getText())
			$text:="Cached: "+$saved.label
			If (($now-$saved.seconds)<900)
				return $text
			End if
		End if
		$req:=4D.HTTPRequest.new($url; {timeout: 5})
		$req.wait()
		If ($req.response#Null)
			If ($req.response.status=200)
				var $label : Text
				$label:=This.parse($req.response.body)
				If ($label#"")
					$text:=$label+"   /   retrieved "+String(Current date)+" "+String(Current time)
					$cache.setText(JSON Stringify({source: $url; seconds: $now; label: $text}))
				End if
			End if
		End if
	Catch
		$text:=$text+"  (refresh failed)"
	End try
