=== Yap Voice Typing: Dictation for Block Editor ===
Contributors: glp1prices
Tags: voice typing, dictation, speech to text, block editor, accessibility
Requires at least: 6.2
Tested up to: 6.9
Requires PHP: 7.4
Stable tag: 1.0.0
License: GPLv2 or later
License URI: https://www.gnu.org/licenses/gpl-2.0.html

Dictate posts directly into the WordPress Block Editor with voice typing and export site vocabulary for 100% offline dictation with Yap.

== Description ==

**Yap Voice Typing** adds a clean dictation sidebar directly inside the WordPress Block Editor (Gutenberg) so bloggers, journalists, educators, clinicians, and writers can speak drafts straight into paragraph blocks without leaving WordPress.

### Key Features

* **Hands-free Block Editor dictation:** Open the Yap Voice Typing sidebar in any post or page, click Start Dictating, and speak naturally into your microphone.
* **Append or split blocks:** Choose whether dictated phrases append smoothly to the selected paragraph block or create a new paragraph block automatically.
* **Auto-capitalization and punctuation:** Clean up spoken phrases into readable sentences as you dictate.
* **18+ dictation languages:** Switch between English, German, French, Spanish, Dutch, Italian, Portuguese, Polish, Swedish, Danish, Norwegian, Finnish, Japanese, Korean, and Mandarin.
* **Export Site Terms for Yap Custom Words:** Export your WordPress categories, tags, and post title as `yap-custom-words.json` so specialized brand names, medical/legal terms, and jargon are always spelled accurately when using Yap Desktop.
* **Lightweight and zero bloat:** Loads only inside the Block Editor with zero front-end scripts, zero database tables, zero API keys, and zero telemetry.

### Privacy & How Speech Recognition Works

* Inside the WordPress Block Editor, this plugin uses your browser's built-in Web Speech API (`SpeechRecognition` / `webkitSpeechRecognition`). Nothing is sent to your WordPress server or to Yap's servers. Depending on your browser and operating system, browser-provided speech recognition may process audio on-device (for example on modern Apple Silicon macOS with Safari) or through your browser vendor's speech service (for example Google in Chrome or Microsoft in Edge).
* If you need **100% offline, on-device dictation** where audio never leaves your computer in any app (WordPress, email, docs, notes, or code editors), you can optionally pair this plugin with [Yap for Mac and Windows](https://yapapp.cc/download?utm_source=wordpress-plugin&utm_medium=store&utm_campaign=wordpress-dictation).

== Installation ==

1. Upload the `yap-voice-typing` folder to the `/wp-content/plugins/` directory, or install the plugin directly through the WordPress Plugins screen.
2. Activate the plugin through the **Plugins** screen in WordPress.
3. Open any post or page in the Block Editor and click the **Yap Voice Typing** microphone icon in the top-right toolbar.
4. Click **Start Dictating**, allow microphone access when prompted by your browser, and speak.

== Frequently Asked Questions ==

= Does this plugin send my audio or posts to Yap's servers? =

No. This plugin makes zero network requests to Yap and stores zero telemetry. In-editor dictation uses your browser's built-in Web Speech API directly in the browser.

= Which browsers support in-editor dictation? =

Chrome, Edge, and Safari support the browser Web Speech API. If you use Firefox or want guaranteed 100% on-device speech recognition across all applications, you can use the optional Yap desktop app for Mac or Windows.

= Does it slow down my public website? =

No. Assets are enqueued exclusively via `enqueue_block_editor_assets` and never load on public front-end pages.

== Screenshots ==

1. Yap Voice Typing sidebar inside the WordPress Block Editor showing live dictation controls, language selector, and site vocabulary export.

== Changelog ==

= 1.0.0 =
* Initial release with WordPress Block Editor dictation sidebar, 18+ languages, auto-capitalization/punctuation, paragraph append or split modes, and Yap Custom Words JSON export.

== Upgrade Notice ==

= 1.0.0 =
Initial release of Yap Voice Typing for the WordPress Block Editor.
