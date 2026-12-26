-- Paste Latest Local Yap Dictation (100% offline, read-only SQLite)
-- Works with Mac Direct, Setapp, and Mac App Store editions of Yap (https://yapapp.cc/mac)
-- Use inside macOS Shortcuts ("Run AppleScript"), Automator Quick Actions, Keyboard Maestro, or BetterTouchTool.

on run
	set pyCode to "import os, sqlite3; dirs=[os.environ.get('YAP_DATA_DIR',''), os.path.expanduser('~/Library/Application Support/Yap'), os.path.expanduser('~/Library/Containers/cc.yapapp.mac/Data/Library/Application Support/Yap')]; dbs=[os.path.join(d,'dictation-history','history.sqlite') for d in dirs if d and os.path.isfile(os.path.join(d,'dictation-history','history.sqlite'))]; assert dbs, 'NO_DB'; c=sqlite3.connect('file:'+dbs[0]+'?mode=ro', uri=True); r=c.execute(\"SELECT text FROM dictations WHERE text IS NOT NULL AND trim(text)!='' ORDER BY created_at DESC LIMIT 1\").fetchone(); c.close(); print(r[0] if r else '', end='')"
	try
		set latestText to do shell script "python3 -c " & quoted form of pyCode
	on error errMsg
		display notification "Yap local history not found on this Mac." with title "Yap Dictation"
		return ""
	end try
	if latestText is "" then
		display notification "No Yap dictations found yet." with title "Yap Dictation"
		return ""
	end if
	set the clipboard to latestText
	return latestText
end run
