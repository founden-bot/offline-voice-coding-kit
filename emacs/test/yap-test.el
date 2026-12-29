;;; yap-test.el --- ERT tests for yap.el -*- lexical-binding: t; -*-

;;; Code:

(require 'ert)
(require 'yap)

(ert-deftest yap-test-extract-terms ()
  (let ((terms (yap-extract-terms-from-string
                "* Atrial Fibrillation\nPrescribed **apixaban** and monitor `ECG_QTC` with HIPAA-compliant notes.\n")))
    (should (member "Atrial Fibrillation" terms))
    (should (member "apixaban" terms))
    (should (member "ECG_QTC" terms))
    (should (member "HIPAA-compliant" terms))))

(ert-deftest yap-test-merge-custom-words ()
  (let* ((tmp (make-temp-file "yap-el-test-" t))
         (yap-data-dir tmp))
    (unwind-protect
        (let ((r1 (yap-merge-custom-words '("apixaban" "HIPAA" "apixaban")))
              (r2 (yap-merge-custom-words '("Apixaban" "Chancery"))))
          (should (equal (plist-get r1 :added) '("apixaban" "HIPAA")))
          (should (= (plist-get r1 :total) 2))
          (should (equal (plist-get r2 :added) '("Chancery")))
          (should (= (plist-get r2 :total) 3))
          (should (= (logand (file-modes (plist-get r2 :path)) #o777) #o600)))
      (delete-directory tmp t))))

(ert-deftest yap-test-read-history ()
  (let* ((tmp (make-temp-file "yap-el-db-" t))
         (db-dir (expand-file-name "dictation-history" tmp))
         (db-path (expand-file-name "history.sqlite" db-dir))
         (yap-data-dir tmp))
    (unwind-protect
        (progn
          (make-directory db-dir t)
          (should (= 0 (call-process
                        "sqlite3" nil nil nil db-path
                        "CREATE TABLE dictations (id INTEGER PRIMARY KEY, text TEXT, created_at TEXT);
                         INSERT INTO dictations (text, created_at) VALUES
                           ('First offline note.', '2026-12-29T18:00:00Z'),
                           ('Latest Emacs dictation.', '2026-12-29T19:00:00Z');")))
          (let ((items (yap-read-history 5)))
            (should (= (length items) 2))
            (should (equal (alist-get 'text (car items)) "Latest Emacs dictation."))))
      (delete-directory tmp t))))

(provide 'yap-test)
;;; yap-test.el ends here
