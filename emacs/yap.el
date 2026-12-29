;;; yap.el --- Offline voice dictation history and Custom Words for Yap -*- lexical-binding: t; -*-

;; Copyright (C) 2026 O-mega Enterprise, Inc. (Yap)

;; Author: Yap <hello@yapapp.cc>
;; Maintainer: Yap <hello@yapapp.cc>
;; URL: https://github.com/founden-bot/offline-voice-coding-kit/tree/main/emacs
;; Version: 1.0.0
;; Package-Requires: ((emacs "27.1"))
;; Keywords: convenience, tools, wp

;; Permission is hereby granted, free of charge, to any person obtaining a copy
;; of this software and associated documentation files (the "Software"), to deal
;; in the Software without restriction, including without limitation the rights
;; to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
;; copies of the Software, and to permit persons to whom the Software is
;; furnished to do so, subject to the following conditions:
;;
;; The above copyright notice and this permission notice shall be included in
;; all copies or substantial portions of the Software.
;;
;; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
;; IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
;; FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
;; AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
;; LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
;; OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
;; THE SOFTWARE.

;;; Commentary:

;; yap.el connects Emacs (including Org mode, Markdown, LaTeX, and code
;; buffers) with Yap, the 100% on-device offline voice dictation app for
;; macOS and Windows (https://yapapp.cc).
;;
;; Everything stays local on your machine with zero cloud uploads:
;;
;; - `yap-insert-latest': Insert your most recent local Yap dictation at point.
;; - `yap-insert-history': Search and insert from your local Yap SQLite
;;   dictation history using `completing-read'.
;; - `yap-add-custom-word': Save the active region or a prompted term into
;;   Yap's local `custom-words.json' so specialized vocabulary is always
;;   spelled accurately offline.
;; - `yap-sync-buffer-words': Extract Org/Markdown headings, code identifiers,
;;   and technical terms from the current buffer into Yap Custom Words.
;; - `yap-transcribe-file': Transcribe a local audio file offline via the
;;   `yap-transcribe' CLI and insert the text at point.

;;; Code:

(require 'cl-lib)
(require 'json)
(require 'subr-x)

(defgroup yap nil
  "Offline voice dictation companion for Yap."
  :group 'convenience
  :prefix "yap-")

(defcustom yap-data-dir nil
  "Optional explicit path to Yap's local application data directory.
When nil, `yap' auto-detects Direct Mac, Mac App Store, Setapp, Direct
Windows, and Microsoft Store locations."
  :type '(choice (const :tag "Auto-detect" nil) directory)
  :group 'yap)

(defcustom yap-sqlite-executable "sqlite3"
  "Fallback `sqlite3' executable used when built-in SQLite is unavailable."
  :type 'string
  :group 'yap)

(defcustom yap-transcribe-executable "yap-transcribe"
  "Executable used by `yap-transcribe-file' for offline audio transcription."
  :type 'string
  :group 'yap)

(defcustom yap-history-limit 200
  "Maximum number of recent dictations read from local Yap SQLite history."
  :type 'integer
  :group 'yap)

(defconst yap-download-url
  "https://yapapp.cc/download?utm_source=melpa&utm_medium=store&utm_campaign=emacs-dictation"
  "Download page for Yap for Mac and Windows.")

(defconst yap--stop-words
  '("the" "and" "for" "with" "that" "this" "from" "have" "your" "into"
    "about" "notes" "note" "todo" "done" "true" "false" "null" "none"
    "http" "https" "summary" "overview" "date" "title" "section" "draft")
  "Common words excluded during automatic buffer term extraction.")

(defun yap--candidate-data-dirs ()
  "Return ordered list of candidate local Yap data directories."
  (let* ((env-dir (getenv "YAP_DATA_DIR"))
         (home (expand-file-name "~"))
         (dirs '()))
    (when (and yap-data-dir (not (string-empty-p yap-data-dir)))
      (push (expand-file-name yap-data-dir) dirs))
    (when (and env-dir (not (string-empty-p env-dir)))
      (push (expand-file-name env-dir) dirs))
    (cond
     ((eq system-type 'darwin)
      (dolist (rel '("Library/Application Support/Yap"
                     "Library/Group Containers/group.cc.yapapp.yap/Library/Application Support/Yap"
                     "Library/Containers/cc.yapapp.yap/Data/Library/Application Support/Yap"
                     "Library/Application Support/Yap Setapp"))
        (push (expand-file-name rel home) dirs)))
     ((memq system-type '(windows-nt ms-dos cygwin))
      (let* ((appdata (or (getenv "APPDATA")
                          (expand-file-name "AppData/Roaming" home)))
             (local-appdata (or (getenv "LOCALAPPDATA")
                                (expand-file-name "AppData/Local" home)))
             (packages (expand-file-name "Packages" local-appdata)))
        (push (expand-file-name "Yap" appdata) dirs)
        (when (file-directory-p packages)
          (dolist (entry (directory-files packages nil "yap" t))
            (push (expand-file-name
                   (concat entry "/LocalCache/Roaming/Yap")
                   packages)
                  dirs)))))
     (t
      (let ((xdg (or (getenv "XDG_CONFIG_HOME")
                     (expand-file-name ".config" home))))
        (push (expand-file-name "Yap" xdg) dirs)
        (push (expand-file-name ".yap" home) dirs))))
    (delete-dups (nreverse dirs))))

(defun yap-history-db-path ()
  "Return path to the newest existing local Yap SQLite history file, or nil."
  (let ((found '()))
    (dolist (dir (yap--candidate-data-dirs))
      (let ((candidate (expand-file-name "dictation-history/history.sqlite" dir)))
        (when (file-readable-p candidate)
          (let ((mtime (float-time (file-attribute-modification-time
                                    (file-attributes candidate)))))
            (push (cons mtime candidate) found)))))
    (when found
      (cdar (sort found (lambda (a b) (> (car a) (car b))))))))

(defun yap-custom-words-path ()
  "Return path to local Yap `custom-words.json'."
  (let ((dirs (yap--candidate-data-dirs)))
    (or (cl-loop for dir in dirs
                 for p = (expand-file-name "custom-words.json" dir)
                 when (file-exists-p p) return p)
        (cl-loop for dir in dirs
                 when (file-directory-p dir)
                 return (expand-file-name "custom-words.json" dir))
        (expand-file-name "custom-words.json" (car dirs)))))

(defun yap--query-sqlite-cli (db-path sql)
  "Run SQL against DB-PATH via `yap-sqlite-executable' returning parsed JSON."
  (unless (executable-find yap-sqlite-executable)
    (user-error "Built-in SQLite unavailable and `%s' not found" yap-sqlite-executable))
  (with-temp-buffer
    (let ((exit-code (call-process yap-sqlite-executable nil t nil
                                   "-readonly" "-json" db-path sql)))
      (if (/= exit-code 0)
          nil
        (let ((raw (string-trim (buffer-string))))
          (if (string-empty-p raw)
              nil
            (json-parse-string raw :object-type 'alist :array-type 'list)))))))

(defun yap--query-sqlite-builtin (db-path sql)
  "Run SQL against DB-PATH using Emacs 29+ built-in SQLite support."
  (let ((db (sqlite-open db-path)))
    (unwind-protect
        (let* ((res (sqlite-select db sql nil 'full))
               (cols (car res))
               (rows (cdr res)))
          (mapcar (lambda (row)
                    (cl-mapcar (lambda (c v) (cons (intern c) v)) cols row))
                  rows))
      (sqlite-close db))))

(defun yap--sqlite-query (db-path sql)
  "Query DB-PATH with SQL using built-in SQLite when available, else CLI."
  (if (and (fboundp 'sqlite-available-p) (sqlite-available-p))
      (yap--query-sqlite-builtin db-path sql)
    (yap--query-sqlite-cli db-path sql)))

(defun yap-read-history (&optional limit)
  "Return a list of alists with keys `id', `text', and `created_at'.
Reads up to LIMIT entries (defaults to `yap-history-limit') from the local
Yap SQLite database in read-only mode."
  (let ((db-path (yap-history-db-path)))
    (unless db-path
      (user-error "No local Yap dictation history found. Install Yap at %s"
                  yap-download-url))
    (let* ((tables (mapcar (lambda (r) (downcase (format "%s" (alist-get 'name r))))
                           (yap--sqlite-query
                            db-path
                            "SELECT name FROM sqlite_master WHERE type='table';")))
           (table (cond ((member "dictations" tables) "dictations")
                        ((member "history" tables) "history")
                        (t nil))))
      (unless table
        (user-error "Unrecognized Yap history schema in %s" db-path))
      (let* ((cols (mapcar (lambda (r) (downcase (format "%s" (alist-get 'name r))))
                           (yap--sqlite-query
                            db-path
                            (format "PRAGMA table_info(%s);" table))))
             (text-col (cond ((member "text" cols) "text")
                             ((member "transcript" cols) "transcript")
                             (t nil)))
             (ts-col (cond ((member "created_at" cols) "created_at")
                           ((member "timestamp" cols) "timestamp")
                           (t "rowid")))
             (id-col (if (member "id" cols) "id" "rowid"))
             (lim (max 1 (min 500 (or limit yap-history-limit)))))
        (unless text-col
          (user-error "No text column in Yap history table `%s'" table))
        (yap--sqlite-query
         db-path
         (format "SELECT %s AS id, %s AS text, %s AS created_at FROM %s WHERE %s IS NOT NULL AND TRIM(%s) != '' ORDER BY %s DESC LIMIT %d;"
                 id-col text-col ts-col table text-col text-col ts-col lim))))))

;;;###autoload
(defun yap-insert-latest ()
  "Insert the most recent local Yap offline dictation at point."
  (interactive)
  (let* ((items (yap-read-history 1))
         (text (alist-get 'text (car items))))
    (unless (and text (not (string-empty-p (string-trim text))))
      (user-error "No local Yap dictations recorded yet"))
    (insert (string-trim text))
    (message "Inserted latest Yap dictation.")))

;;;###autoload
(defun yap-insert-history ()
  "Search local Yap dictation history and insert the selected entry at point."
  (interactive)
  (let* ((items (yap-read-history yap-history-limit))
         (candidates
          (mapcar (lambda (item)
                    (let* ((text (string-trim (format "%s" (alist-get 'text item))))
                           (ts (format "%s" (or (alist-get 'created_at item) "")))
                           (preview (replace-regexp-in-string "[\r\n]+" " " text))
                           (label (if (string-empty-p ts)
                                      preview
                                    (format "[%s] %s" ts preview))))
                      (cons label text)))
                  items)))
    (unless candidates
      (user-error "No local Yap dictations recorded yet"))
    (let* ((choice (completing-read "Insert Yap dictation: " candidates nil t))
           (text (cdr (assoc choice candidates))))
      (when text
        (insert text)
        (message "Inserted Yap dictation.")))))

(defun yap--read-custom-words (words-path)
  "Read existing words list and raw object from WORDS-PATH."
  (if (not (file-exists-p words-path))
      (cons '() nil)
    (with-temp-buffer
      (insert-file-contents words-path)
      (let ((raw (json-parse-buffer :object-type 'alist :array-type 'list)))
        (cond
         ((and (listp raw) (not (consp (car raw))))
          (cons (mapcar (lambda (w) (string-trim (format "%s" w))) raw) nil))
         ((alist-get 'words raw)
          (cons (mapcar (lambda (w) (string-trim (format "%s" w)))
                        (alist-get 'words raw))
                raw))
         (t (cons '() raw)))))))

(defun yap-merge-custom-words (new-words)
  "Merge NEW-WORDS into local Yap `custom-words.json' atomically (mode 0600).
Returns a plist with `:path', `:added', and `:total'."
  (let* ((words-path (yap-custom-words-path))
         (dir (file-name-directory words-path))
         (existing-pair (yap--read-custom-words words-path))
         (existing (car existing-pair))
         (raw (cdr existing-pair))
         (seen (make-hash-table :test 'equal))
         (merged (copy-sequence existing))
         (added '()))
    (make-directory dir t)
    (dolist (w existing)
      (puthash (downcase w) t seen))
    (dolist (w new-words)
      (let ((clean (string-trim (replace-regexp-in-string "[ \t\r\n]+" " " (format "%s" w)))))
        (when (and (>= (length clean) 2)
                   (<= (length clean) 80)
                   (not (gethash (downcase clean) seen)))
          (puthash (downcase clean) t seen)
          (setq merged (append merged (list clean)))
          (push clean added))))
    (let* ((payload (if (and raw (listp raw) (consp (car raw)))
                        (let ((copy (copy-alist raw)))
                          (setf (alist-get 'words copy) (vconcat merged))
                          copy)
                      `((version . 1) (words . ,(vconcat merged)))))
           (tmp-path (format "%s.%d.tmp" words-path (emacs-pid)))
           (default-file-modes #o600))
      (with-temp-file tmp-path
        (insert (json-serialize payload))
        (insert "\n"))
      (set-file-modes tmp-path #o600)
      (rename-file tmp-path words-path t)
      (set-file-modes words-path #o600))
    (list :path words-path :added (nreverse added) :total (length merged))))

;;;###autoload
(defun yap-add-custom-word (word)
  "Add WORD (defaults to active region) to local Yap Custom Words."
  (interactive
   (list
    (if (use-region-p)
        (string-trim (buffer-substring-no-properties (region-beginning) (region-end)))
      (read-string "Add term to Yap Custom Words: "))))
  (when (string-empty-p (string-trim word))
    (user-error "Word cannot be empty"))
  (let* ((res (yap-merge-custom-words (list word)))
         (added (plist-get res :added))
         (total (plist-get res :total)))
    (if added
        (message "Added \"%s\" to Yap Custom Words (%d total)." (car added) total)
      (message "\"%s\" is already in Yap Custom Words (%d total)." word total))))

(defun yap-extract-terms-from-string (content)
  "Extract Org/Markdown headings, inline code, and technical terms from CONTENT."
  (let ((terms '())
        (seen (make-hash-table :test 'equal)))
    (cl-flet ((add-term (raw)
                (let ((clean (string-trim
                              (replace-regexp-in-string
                               "\\`[`*_~#\\[\\](){}\"'.,:;!?<>/-]+\\|[`*_~#\\[\\](){}\"'.,:;!?<>/-]+\\'"
                               "" (or raw "")))))
                  (when (and (>= (length clean) 2)
                             (<= (length clean) 60)
                             (not (string-match-p "\\`[0-9]+\\'" clean))
                             (not (member (downcase clean) yap--stop-words))
                             (not (gethash (downcase clean) seen)))
                    (puthash (downcase clean) t seen)
                    (push clean terms)))))
      (with-temp-buffer
        (insert (or content ""))
        ;; Org headings (* Heading) and Markdown headings (# Heading)
        (goto-char (point-min))
        (while (re-search-forward "^\\(?:\\*+\\|#+\\)[ \t]+\\([^\n]+\\)$" nil t)
          (let ((h (string-trim (match-string 1))))
            (when (<= (length (split-string h)) 4)
              (add-term h))))
        ;; Inline code (`foo_bar` or ~foo_bar~)
        (goto-char (point-min))
        (while (re-search-forward "[`~]\\([^`~\n \t]\\{2,40\\}\\)[`~]" nil t)
          (when (string-match-p "[A-Za-z]" (match-string 1))
            (add-term (match-string 1))))
        ;; Bold terms (**term**)
        (goto-char (point-min))
        (while (re-search-forward "\\*\\*\\([^* \t\n][^*\n]\\{1,48\\}\\)\\*\\*" nil t)
          (let ((b (string-trim (match-string 1))))
            (when (<= (length (split-string b)) 4)
              (add-term b))))
        ;; Acronyms, camelCase, hyphenated technical/medical/legal terms
        (goto-char (point-min))
        (let ((case-fold-search nil))
          (while (re-search-forward
                  "\\b\\(?:[A-Z]\\{2,\\}[A-Za-z0-9-]*\\|[a-z]+[A-Z][A-Za-z0-9]*\\|[A-Za-z]\\{2,\\}-[A-Za-z0-9-]\\{2,\\}\\)\\b"
                  nil t)
            (add-term (match-string 0))))))
    (let ((ordered (nreverse terms)))
      (if (> (length ordered) 60)
          (cl-subseq ordered 0 60)
        ordered))))

;;;###autoload
(defun yap-sync-buffer-words ()
  "Extract specialized terms from current buffer into local Yap Custom Words."
  (interactive)
  (let* ((terms (yap-extract-terms-from-string
                 (buffer-substring-no-properties (point-min) (point-max))))
         (res (yap-merge-custom-words terms))
         (added (plist-get res :added))
         (total (plist-get res :total)))
    (message "Yap Custom Words: added %d terms from buffer (%d total)."
             (length added) total)))

;;;###autoload
(defun yap-transcribe-file (audio-file)
  "Transcribe AUDIO-FILE offline via `yap-transcribe' and insert at point."
  (interactive "fAudio file to transcribe offline: ")
  (let* ((expanded (expand-file-name audio-file))
         (exe (executable-find yap-transcribe-executable))
         (npx (executable-find "npx")))
    (unless (file-readable-p expanded)
      (user-error "Cannot read audio file: %s" expanded))
    (let ((output
           (with-temp-buffer
             (let ((exit-code
                    (cond
                     (exe (call-process exe nil t nil expanded))
                     (npx (call-process npx nil t nil "-y" "@yapapp-cc/yap-mcp" expanded))
                     (t (user-error "Install @yapapp-cc/yap-mcp (npm i -g @yapapp-cc/yap-mcp) or Yap from %s"
                                    yap-download-url)))))
               (unless (= exit-code 0)
                 (user-error "yap-transcribe failed (%d): %s"
                             exit-code (string-trim (buffer-string))))
               (string-trim (buffer-string))))))
      (insert output)
      (message "Inserted offline Yap transcript for %s."
               (file-name-nondirectory expanded)))))

(provide 'yap)
;;; yap.el ends here
