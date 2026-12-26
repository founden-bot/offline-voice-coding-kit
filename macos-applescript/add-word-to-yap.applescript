-- Add Clipboard or Passed Text to Local Yap Custom Words (100% offline, atomic 0600 JSON)
-- Works with Mac Direct, Setapp, and Mac App Store editions of Yap (https://yapapp.cc/custom-vocabulary)

on run argv
	set termText to ""
	if (count of argv) > 0 then
		set termText to item 1 of argv
	else
		set termText to (the clipboard as text)
	end if
	if termText is "" then
		display notification "Copy a word or term first." with title "Yap Words"
		return "EMPTY"
	end if
	set pyCode to "import json, os, sys, tempfile; term=sys.argv[1].strip(); dirs=[os.environ.get('YAP_DATA_DIR',''), os.path.expanduser('~/Library/Application Support/Yap'), os.path.expanduser('~/Library/Containers/cc.yapapp.mac/Data/Library/Application Support/Yap')]; target=next((d for d in dirs if d and os.path.isdir(d)), dirs[1]); os.makedirs(target, exist_ok=True); p=os.path.join(target,'custom-words.json'); data={'version':1,'words':[],'declined':[]}; raw=(json.load(open(p,encoding='utf-8')) if os.path.isfile(p) else {}); data['version']=raw.get('version',1) if isinstance(raw,dict) else 1; data['words']=list(raw.get('words',[])) if isinstance(raw,dict) else []; data['declined']=list(raw.get('declined',[])) if isinstance(raw,dict) else []; seen={(e.get('word','') if isinstance(e,dict) else str(e)).strip().lower() for e in data['words']}; exists=term.lower() in seen; (None if exists else data['words'].append({'word':term,'heard':[]})); data['declined']=[d for d in data['declined'] if str(d).strip().lower()!=term.lower()]; fd,tmp=tempfile.mkstemp(prefix='.custom-words-',suffix='.json',dir=target); f=os.fdopen(fd,'w',encoding='utf-8'); json.dump(data,f,indent=2,ensure_ascii=False); f.write(chr(10)); f.close(); os.chmod(tmp,0o600); os.replace(tmp,p); print('EXISTS' if exists else 'ADDED', end='')"
	set statusText to do shell script "python3 -c " & quoted form of pyCode & " " & quoted form of termText
	if statusText is "EXISTS" then
		display notification ("Already in Yap Words: " & termText) with title "Yap Words"
	else
		display notification ("Added to Yap Words: " & termText) with title "Yap Words"
	end if
	return statusText
end run
