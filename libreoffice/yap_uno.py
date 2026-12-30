"""LibreOffice Writer UNO component for Yap Offline Dictation.

Implements XJobExecutor for the Yap Dictation menu actions defined in Addons.xcu.
"""

import locale
import webbrowser

import uno
import unohelper
from com.sun.star.awt import MessageBoxButtons, MessageBoxType
from com.sun.star.task import XJobExecutor

import yap_core

IMPL_NAME = "cc.yapapp.libreoffice.YapJob"
SERVICE_NAMES = (IMPL_NAME, "com.sun.star.task.Job")


class YapJobExecutor(unohelper.Base, XJobExecutor):
    def __init__(self, ctx):
        self.ctx = ctx

    def _desktop(self):
        return self.ctx.ServiceManager.createInstanceWithContext(
            "com.sun.star.frame.Desktop", self.ctx
        )

    def _message_box(self, title, message):
        try:
            desktop = self._desktop()
            frame = desktop.getCurrentFrame()
            window = frame.getContainerWindow() if frame else None
            toolkit = self.ctx.ServiceManager.createInstanceWithContext(
                "com.sun.star.awt.Toolkit", self.ctx
            )
            box = toolkit.createMessageBox(
                window,
                MessageBoxType.INFOBOX,
                MessageBoxButtons.BUTTONS_OK,
                title,
                message,
            )
            box.execute()
        except Exception:
            pass

    def _writer_doc(self):
        doc = self._desktop().getCurrentComponent()
        if doc is None or not doc.supportsService("com.sun.star.text.TextDocument"):
            return None
        return doc

    def _insert_latest(self):
        doc = self._writer_doc()
        if doc is None:
            self._message_box("Yap Offline Dictation", "Open a LibreOffice Writer document first.")
            return
        data_dir = yap_core.resolve_data_dir()
        if data_dir is None:
            self._message_box("Yap Offline Dictation", "Could not locate Yap's local data directory.")
            return
        try:
            latest = yap_core.read_latest_dictation(data_dir)
        except Exception as exc:
            self._message_box("Yap Offline Dictation", "Could not read local Yap history: {}".format(exc))
            return
        if not latest:
            self._message_box(
                "Yap Offline Dictation",
                "No local Yap dictation history was found. Install Yap for Mac or Windows from https://yapapp.cc/libreoffice and dictate first.",
            )
            return
        controller = doc.getCurrentController()
        view_cursor = controller.getViewCursor()
        text = doc.Text
        text.insertString(view_cursor, latest, False)

    def _add_words(self):
        doc = self._writer_doc()
        if doc is None:
            self._message_box("Yap Offline Dictation", "Open a LibreOffice Writer document first.")
            return
        controller = doc.getCurrentController()
        view_cursor = controller.getViewCursor()
        selected = view_cursor.getString()
        if not yap_core.clean_term(selected):
            self._message_box(
                "Yap Offline Dictation",
                "Highlight one or more words, client names, or terms in Writer before adding them to Yap Words.",
            )
            return
        terms = yap_core.split_terms(selected)
        data_dir = yap_core.resolve_data_dir()
        if data_dir is None:
            self._message_box("Yap Offline Dictation", "Could not locate Yap's local data directory.")
            return
        try:
            added, skipped, total = yap_core.add_custom_words(data_dir, terms)
        except Exception as exc:
            self._message_box("Yap Offline Dictation", "Could not update custom-words.json: {}".format(exc))
            return
        if added:
            self._message_box(
                "Yap Offline Dictation",
                "Added {} term(s) to Yap local Words ({} total): {}".format(
                    len(added), total, ", ".join(added)
                ),
            )
        else:
            self._message_box(
                "Yap Offline Dictation",
                "Already in Yap local Words ({} total): {}".format(total, ", ".join(skipped)),
            )

    def _open_transcriber(self):
        loc = ""
        try:
            loc = (locale.getlocale()[0] or "")
        except Exception:
            pass
        webbrowser.open(yap_core.transcriber_url(loc))

    def trigger(self, args):
        action = (args or "").strip()
        if action == "insert_latest":
            self._insert_latest()
        elif action == "add_words":
            self._add_words()
        elif action == "open_transcriber":
            self._open_transcriber()


g_ImplementationHelper = unohelper.ImplementationHelper()
g_ImplementationHelper.addImplementation(YapJobExecutor, IMPL_NAME, SERVICE_NAMES)
