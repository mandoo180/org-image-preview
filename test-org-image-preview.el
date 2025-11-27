;;; test-org-image-preview.el --- Tests for org-image-preview -*- lexical-binding: t -*-

;;; Commentary:
;; Test suite for org-image-preview package.
;; Run with: emacs --batch -l test-org-image-preview.el

;;; Code:

(require 'ert)

;; Add current directory to load path
(add-to-list 'load-path (file-name-directory (or load-file-name buffer-file-name)))

(require 'org-image-preview)

;;; Test helper functions

(defvar test-org-image-preview--test-count 0)
(defvar test-org-image-preview--pass-count 0)
(defvar test-org-image-preview--fail-count 0)

(defun test-org-image-preview--report (name passed &optional message)
  "Report test result for NAME. PASSED is t if test passed, MESSAGE is optional error."
  (setq test-org-image-preview--test-count (1+ test-org-image-preview--test-count))
  (if passed
      (progn
        (setq test-org-image-preview--pass-count (1+ test-org-image-preview--pass-count))
        (message "  PASS: %s" name))
    (setq test-org-image-preview--fail-count (1+ test-org-image-preview--fail-count))
    (message "  FAIL: %s%s" name (if message (format " - %s" message) ""))))

;;; Tests

(defun test-org-image-preview--test-package-loaded ()
  "Test that the package loads correctly."
  (test-org-image-preview--report
   "Package loads correctly"
   (featurep 'org-image-preview)))

(defun test-org-image-preview--test-fetch-function-exists ()
  "Test that the fetch function is defined."
  (test-org-image-preview--report
   "org-image-preview--fetch-image function exists"
   (fboundp 'org-image-preview--fetch-image)))

(defun test-org-image-preview--test-helper-functions-exist ()
  "Test that helper functions are defined."
  (test-org-image-preview--report
   "org-image-update-overlay function exists"
   (fboundp 'org-image-update-overlay))
  (test-org-image-preview--report
   "org-display-user-inline-images function exists"
   (fboundp 'org-display-user-inline-images)))

(defun test-org-image-preview--test-invalid-url-returns-nil ()
  "Test that invalid URLs return nil instead of erroring."
  (let ((result (org-image-preview--fetch-image "https" "not-a-valid-url-at-all.invalid/image.png" nil)))
    (test-org-image-preview--report
     "Invalid URL returns nil (no crash)"
     (null result))))

(defun test-org-image-preview--test-malformed-url-returns-nil ()
  "Test that malformed URLs return nil instead of erroring."
  (let ((result (org-image-preview--fetch-image "https" "" nil)))
    (test-org-image-preview--report
     "Empty URL returns nil (no crash)"
     (null result))))

(defun test-org-image-preview--test-non-image-url-returns-nil ()
  "Test that non-image URLs return nil."
  (let ((result (org-image-preview--fetch-image "https" "//example.com/page.html" nil)))
    (test-org-image-preview--report
     "Non-image URL returns nil"
     (null result))))

(defun test-org-image-preview--test-link-parameters-set ()
  "Test that link parameters are set for http and https."
  (let ((http-params (org-link-get-parameter "http" :image-data-fun))
        (https-params (org-link-get-parameter "https" :image-data-fun))
        (http-preview (org-link-get-parameter "http" :preview))
        (https-preview (org-link-get-parameter "https" :preview)))
    ;; Either :image-data-fun or :preview should be set depending on org version
    (test-org-image-preview--report
     "HTTP link parameter is set"
     (or http-params http-preview))
    (test-org-image-preview--report
     "HTTPS link parameter is set"
     (or https-params https-preview))))

(defun test-org-image-preview--test-skip-mode ()
  "Test that skip mode prevents fetching."
  (let ((org-display-remote-inline-images 'skip))
    (test-org-image-preview--report
     "Skip mode returns nil"
     (null (org-image-preview--fetch-image "https" "//example.com/image.png" nil)))))

(defun test-org-image-preview--test-404-url-returns-nil ()
  "Test that 404 URLs return nil instead of erroring."
  (let ((result (org-image-preview--fetch-image "https" "//httpstat.us/404.png" nil)))
    (test-org-image-preview--report
     "404 URL returns nil (no crash)"
     (null result))))

;;; Test runner

(defun test-org-image-preview-run-all ()
  "Run all tests and report results.
Returns t if all tests passed, nil otherwise."
  (interactive)
  (message "")
  (message "Running org-image-preview tests...")
  (message "================================")
  
  ;; Reset counters
  (setq test-org-image-preview--test-count 0)
  (setq test-org-image-preview--pass-count 0)
  (setq test-org-image-preview--fail-count 0)
  
  ;; Run tests
  (test-org-image-preview--test-package-loaded)
  (test-org-image-preview--test-fetch-function-exists)
  (test-org-image-preview--test-helper-functions-exist)
  (test-org-image-preview--test-invalid-url-returns-nil)
  (test-org-image-preview--test-malformed-url-returns-nil)
  (test-org-image-preview--test-non-image-url-returns-nil)
  (test-org-image-preview--test-link-parameters-set)
  (test-org-image-preview--test-skip-mode)
  (test-org-image-preview--test-404-url-returns-nil)
  
  ;; Report summary
  (message "================================")
  (message "Results: %d/%d tests passed"
           test-org-image-preview--pass-count
           test-org-image-preview--test-count)
  
  (if (= test-org-image-preview--fail-count 0)
      (progn
        (message "All tests passed!")
        (when noninteractive (kill-emacs 0))
        t)
    (message "%d test(s) failed" test-org-image-preview--fail-count)
    (when noninteractive (kill-emacs 1))
    nil))

;; Run tests when loaded in batch mode
(when noninteractive
  (test-org-image-preview-run-all))

(provide 'test-org-image-preview)

;;; test-org-image-preview.el ends here
