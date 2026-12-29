(function (wp) {
	'use strict';

	if (!wp || !wp.plugins || !wp.element || !wp.components || !wp.data || !wp.blocks) {
		return;
	}

	var registerPlugin = wp.plugins.registerPlugin;
	var el = wp.element.createElement;
	var Fragment = wp.element.Fragment;
	var useState = wp.element.useState;
	var useRef = wp.element.useRef;
	var useEffect = wp.element.useEffect;
	var __ = wp.i18n ? wp.i18n.__ : function (s) { return s; };

	var PluginSidebar = (wp.editor && wp.editor.PluginSidebar) || (wp.editPost && wp.editPost.PluginSidebar);
	var PluginSidebarMoreMenuItem = (wp.editor && wp.editor.PluginSidebarMoreMenuItem) || (wp.editPost && wp.editPost.PluginSidebarMoreMenuItem);

	if (!PluginSidebar) {
		return;
	}

	var Button = wp.components.Button;
	var PanelBody = wp.components.PanelBody;
	var SelectControl = wp.components.SelectControl;
	var ToggleControl = wp.components.ToggleControl;
	var Notice = wp.components.Notice;

	var config = window.yapvtConfig || {};

	var LANGUAGES = [
		{ label: 'English (US)', value: 'en-US' },
		{ label: 'English (UK)', value: 'en-GB' },
		{ label: 'English (Australia)', value: 'en-AU' },
		{ label: 'German (Deutsch)', value: 'de-DE' },
		{ label: 'French (Francais)', value: 'fr-FR' },
		{ label: 'Spanish (Espanol)', value: 'es-ES' },
		{ label: 'Dutch (Nederlands)', value: 'nl-NL' },
		{ label: 'Italian (Italiano)', value: 'it-IT' },
		{ label: 'Portuguese (Brasil)', value: 'pt-BR' },
		{ label: 'Portuguese (Portugal)', value: 'pt-PT' },
		{ label: 'Polish (Polski)', value: 'pl-PL' },
		{ label: 'Swedish (Svenska)', value: 'sv-SE' },
		{ label: 'Danish (Dansk)', value: 'da-DK' },
		{ label: 'Norwegian (Norsk)', value: 'nb-NO' },
		{ label: 'Finnish (Suomi)', value: 'fi-FI' },
		{ label: 'Japanese', value: 'ja-JP' },
		{ label: 'Korean', value: 'ko-KR' },
		{ label: 'Chinese (Mandarin)', value: 'zh-CN' }
	];

	function defaultLanguage() {
		var loc = String(config.locale || 'en_US').replace('_', '-');
		for (var i = 0; i < LANGUAGES.length; i++) {
			if (LANGUAGES[i].value.toLowerCase() === loc.toLowerCase()) {
				return LANGUAGES[i].value;
			}
		}
		var prefix = loc.split('-')[0].toLowerCase();
		for (var j = 0; j < LANGUAGES.length; j++) {
			if (LANGUAGES[j].value.toLowerCase().indexOf(prefix + '-') === 0) {
				return LANGUAGES[j].value;
			}
		}
		return 'en-US';
	}

	function cleanTranscript(raw, autoPunctuate) {
		var text = String(raw || '').replace(/\s+/g, ' ').trim();
		if (!text) {
			return '';
		}
		if (autoPunctuate) {
			text = text.charAt(0).toUpperCase() + text.slice(1);
			if (!/[.!?]$/.test(text)) {
				text += '.';
			}
		}
		return text;
	}

	function insertTextIntoEditor(text, asNewParagraph) {
		var select = wp.data.select('core/block-editor');
		var dispatch = wp.data.dispatch('core/block-editor');
		if (!select || !dispatch) {
			return;
		}

		if (!asNewParagraph) {
			var selected = select.getSelectedBlock();
			if (selected && selected.name === 'core/paragraph') {
				var current = (selected.attributes && selected.attributes.content) ? String(selected.attributes.content) : '';
				var sep = current && !/\s$/.test(current) ? ' ' : '';
				dispatch.updateBlockAttributes(selected.clientId, {
					content: current + sep + text
				});
				return;
			}
		}

		var block = wp.blocks.createBlock('core/paragraph', { content: text });
		dispatch.insertBlocks(block);
	}

	function exportCustomWordsJson() {
		var terms = Array.isArray(config.siteTerms) ? config.siteTerms.slice() : [];
		var editorSelect = wp.data.select('core/editor');
		if (editorSelect && editorSelect.getEditedPostAttribute) {
			var title = String(editorSelect.getEditedPostAttribute('title') || '').trim();
			if (title && title.length >= 2 && title.length <= 80) {
				terms.unshift(title);
			}
		}

		var seen = {};
		var unique = [];
		for (var i = 0; i < terms.length; i++) {
			var clean = String(terms[i] || '').trim();
			var key = clean.toLowerCase();
			if (clean.length >= 2 && !seen[key]) {
				seen[key] = true;
				unique.push(clean);
			}
		}

		var payload = JSON.stringify({ version: 1, words: unique }, null, 2) + '\n';
		var blob = new Blob([payload], { type: 'application/json' });
		var url = URL.createObjectURL(blob);
		var a = document.createElement('a');
		a.href = url;
		a.download = 'yap-custom-words.json';
		document.body.appendChild(a);
		a.click();
		document.body.removeChild(a);
		setTimeout(function () {
			URL.revokeObjectURL(url);
		}, 1000);
		return unique.length;
	}

	function YapVoiceSidebar() {
		var SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
		var supported = Boolean(SpeechRecognition);

		var _lang = useState(defaultLanguage);
		var language = _lang[0];
		var setLanguage = _lang[1];

		var _listening = useState(false);
		var listening = _listening[0];
		var setListening = _listening[1];

		var _interim = useState('');
		var interim = _interim[0];
		var setInterim = _interim[1];

		var _autoPunct = useState(true);
		var autoPunct = _autoPunct[0];
		var setAutoPunct = _autoPunct[1];

		var _newBlock = useState(false);
		var newBlock = _newBlock[0];
		var setNewBlock = _newBlock[1];

		var _wordCount = useState(0);
		var wordCount = _wordCount[0];
		var setWordCount = _wordCount[1];

		var _status = useState('');
		var status = _status[0];
		var setStatus = _status[1];

		var _error = useState('');
		var error = _error[0];
		var setError = _error[1];

		var recognitionRef = useRef(null);
		var autoPunctRef = useRef(autoPunct);
		var newBlockRef = useRef(newBlock);

		useEffect(function () {
			autoPunctRef.current = autoPunct;
		}, [autoPunct]);

		useEffect(function () {
			newBlockRef.current = newBlock;
		}, [newBlock]);

		useEffect(function () {
			return function () {
				if (recognitionRef.current) {
					try {
						recognitionRef.current.stop();
					} catch (e) {
						// Ignore stop errors on unmount.
					}
					recognitionRef.current = null;
				}
			};
		}, []);

		function stopDictation() {
			if (recognitionRef.current) {
				try {
					recognitionRef.current.stop();
				} catch (e) {
					// Ignore already-stopped recognition.
				}
				recognitionRef.current = null;
			}
			setListening(false);
			setInterim('');
		}

		function startDictation() {
			if (!SpeechRecognition) {
				setError(__('Your browser does not support Web Speech dictation. Try Chrome, Edge, Safari, or Yap Desktop.', 'yap-voice-typing'));
				return;
			}
			setError('');
			setStatus('');

			var rec = new SpeechRecognition();
			rec.lang = language;
			rec.continuous = true;
			rec.interimResults = true;

			rec.onstart = function () {
				setListening(true);
				setStatus(__('Listening... Speak naturally into your microphone.', 'yap-voice-typing'));
			};

			rec.onresult = function (event) {
				var interimText = '';
				for (var i = event.resultIndex; i < event.results.length; i++) {
					var res = event.results[i];
					if (res.isFinal) {
						var cleaned = cleanTranscript(res[0].transcript, autoPunctRef.current);
						if (cleaned) {
							insertTextIntoEditor(cleaned, newBlockRef.current);
							var words = cleaned.split(/\s+/).filter(Boolean).length;
							setWordCount(function (prev) { return prev + words; });
						}
					} else {
						interimText += res[0].transcript;
					}
				}
				setInterim(interimText.trim());
			};

			rec.onerror = function (event) {
				var code = event && event.error ? event.error : 'unknown';
				if (code === 'not-allowed' || code === 'service-not-allowed') {
					setError(__('Microphone permission was denied. Allow microphone access in your browser settings.', 'yap-voice-typing'));
				} else if (code !== 'no-speech' && code !== 'aborted') {
					setError(__('Speech recognition stopped: ', 'yap-voice-typing') + code);
				}
				setListening(false);
				setInterim('');
			};

			rec.onend = function () {
				setListening(false);
				setInterim('');
				recognitionRef.current = null;
			};

			recognitionRef.current = rec;
			try {
				rec.start();
			} catch (err) {
				setError(__('Could not start dictation. Check microphone access and try again.', 'yap-voice-typing'));
				setListening(false);
				recognitionRef.current = null;
			}
		}

		function handleExportWords() {
			var count = exportCustomWordsJson();
			setStatus(__('Exported ', 'yap-voice-typing') + count + __(' site terms to yap-custom-words.json.', 'yap-voice-typing'));
		}

		return el(
			Fragment,
			null,
			PluginSidebarMoreMenuItem
				? el(
					PluginSidebarMoreMenuItem,
					{ target: 'yap-voice-typing-sidebar', icon: 'microphone' },
					__('Yap Voice Typing', 'yap-voice-typing')
				)
				: null,
			el(
				PluginSidebar,
				{
					name: 'yap-voice-typing-sidebar',
					title: __('Yap Voice Typing', 'yap-voice-typing'),
					icon: 'microphone'
				},
				el(
					PanelBody,
					{ title: __('Dictate into Block Editor', 'yap-voice-typing'), initialOpen: true },
					error
						? el(Notice, { status: 'error', isDismissible: false, className: 'yapvt-notice' }, error)
						: null,
					status
						? el(Notice, { status: 'info', isDismissible: false, className: 'yapvt-notice' }, status)
						: null,
					el(
						'div',
						{ className: 'yapvt-controls' },
						el(
							Button,
							{
								variant: listening ? 'secondary' : 'primary',
								isDestructive: listening,
								disabled: !supported,
								onClick: listening ? stopDictation : startDictation,
								className: 'yapvt-record-btn'
							},
							listening
								? __('Stop Dictating', 'yap-voice-typing')
								: __('Start Dictating', 'yap-voice-typing')
						)
					),
					interim
						? el('div', { className: 'yapvt-interim' }, interim)
						: null,
					wordCount > 0
						? el('p', { className: 'yapvt-counter' }, __('Words dictated this session: ', 'yap-voice-typing') + wordCount)
						: null,
					el(SelectControl, {
						label: __('Dictation Language', 'yap-voice-typing'),
						value: language,
						options: LANGUAGES,
						disabled: listening,
						onChange: setLanguage
					}),
					el(ToggleControl, {
						label: __('Auto-capitalize and punctuate', 'yap-voice-typing'),
						checked: autoPunct,
						onChange: setAutoPunct
					}),
					el(ToggleControl, {
						label: __('Insert each phrase as a new paragraph', 'yap-voice-typing'),
						checked: newBlock,
						onChange: setNewBlock
					}),
					el(
						'p',
						{ className: 'yapvt-note' },
						__('Uses your browser built-in speech recognition API. No WordPress server upload or API key is required.', 'yap-voice-typing')
					)
				),
				el(
					PanelBody,
					{ title: __('100% Offline Desktop Dictation & Custom Words', 'yap-voice-typing'), initialOpen: true },
					el(
						'p',
						{ className: 'yapvt-note' },
						__('Need 100% on-device speech recognition with zero cloud processing across WordPress, email, docs, and custom terminology?', 'yap-voice-typing')
					),
					el(
						'div',
						{ className: 'yapvt-controls' },
						el(
							Button,
							{
								variant: 'secondary',
								onClick: handleExportWords,
								className: 'yapvt-export-btn'
							},
							__('Export Site Terms for Yap', 'yap-voice-typing')
						)
					),
					el(
						'p',
						{ className: 'yapvt-links' },
						el(
							'a',
							{
								href: config.downloadUrl || 'https://yapapp.cc/download',
								target: '_blank',
								rel: 'noopener noreferrer'
							},
							__('Get Yap for Mac & Windows (free offline trial)', 'yap-voice-typing')
						)
					)
				)
			)
		);
	}

	registerPlugin('yap-voice-typing', {
		icon: 'microphone',
		render: YapVoiceSidebar
	});
})(window.wp);
