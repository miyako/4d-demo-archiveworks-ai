Case of
	: (Form event code=On Load)
		Form.pref:=Folder(fk user preferences folder).file("MeridianDesk.json")
		Form.settings:={scope: "Collection"; term: ""; dark: False; copper: False}
		If (Form.pref.exists & (Form.capture=Null))
			Form.settings:=JSON Parse(Form.pref.getText())
		End if
		Form.term:=Form.settings.term
		Form.scope:=Form.settings.scope
		If (Form.capture="dark")
			Form.settings.dark:=True
			Form.settings.copper:=True
			Form.scope:="Exposure"
		End if
		Form.actor:="A. Mori"
		Form.feedback:="Select a work, or choose Guide for the blocked loan.     /     History, Condition and Packing issue numbered PDFs."
		DeskTheme
		DeskRefresh
	: (Form event code=On Selection Change)
		If (Form.selected#Null)
			Form.work:=Form.selected
			InspectWork
		End if
	: (Form event code=On Close Box)
		CANCEL
End case
