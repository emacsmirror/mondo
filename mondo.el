;;; mondo.el --- World's scripts, languages, places in any language  -*- lexical-binding: t -*-

;; SPDX-FileCopyrightText: © flandrew <https://flandrew.srht.site/listful>

;;---------------------------------------------------------------------------
;; Author:    flandrew
;; Created:   2025-05-25
;; Updated:   2025-11-22
;; Keywords:  extensions, lisp
;; Homepage:  <https://flandrew.srht.site/listful/software.html>
;;---------------------------------------------------------------------------
;; Package-Version:  0.2.0.1-git
;; Package-Requires: ((emacs "25.1") (xht "2.0") (dash "2.14"))
;;---------------------------------------------------------------------------

;; SPDX-License-Identifier: GPL-3.0-or-later

;; This file is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published
;; by the Free Software Foundation, either version 3 of the License,
;; or (at your option) any later version.
;;
;; This file is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this file. If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:
;;
;; Mondo can translate into (almost) every language the names of the world's
;; scripts, languages, territories (including countries), and countries'
;; subdivisions.
;;
;; Translation happens locally, in your machine.
;;
;; For that, you'll need data from Unicode Consortium's CLDR:
;;   https://en.wikipedia.org/wiki/Common_Locale_Data_Repository
;;
;; That data is available for you to download free of charge, and is licensed
;; under the free and open-source Unicode-3.0 license.
;;
;;;; For all the details, please do see the README
;;
;; Open it easily with:
;;   (find-file-read-only "README.org")   <--- C-x C-e here¹
;;
;; or from any buffer:
;;   M-x mondo-see-readme
;;
;; or read it online:
;;   <https://flandrew.srht.site/listful/sw-emacs-mondo.html>
;;
;; ¹ or the key that ‘eval-last-sexp’ is bound to, if not C-x C-e.
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



;;; Code:
;;;; Libraries

(require 'xml)
(require 'xht)       ; <--also by the author of this package
(require 'dash)
(require 'pcase)
(require 'lisp-mnt)  ; ‘lm-summary’, ‘lm-homepage’, ‘lm-version’, ‘lm-header’


;;;; Backports

(eval-and-compile
  (defalias 'mondo--with-memoization
    (if (fboundp 'with-memoization)
        'with-memoization
      (cons 'macro
            (lambda (place &rest code)
              (gv-letplace (getter setter) place
                `(or ,getter
                     ,(macroexp-let2 nil val (macroexp-progn code)
                        `(progn
                           ,(funcall setter val)
                           ,val)))))))))


;;;; Package metadata

(defvar mondo--name "Mondo")

(defvar mondo--dot-el
  (format "%s.el" (file-name-sans-extension (eval-and-compile
                                              (or load-file-name
                                                  buffer-file-name)))))
(defvar mondo--readme-org
  (expand-file-name "README.org" (file-name-directory mondo--dot-el)))

(defvar mondo--summary  (lm-summary   mondo--dot-el))
(defvar mondo--homepage (lm-homepage  mondo--dot-el))
(defvar mondo--version  (lm-with-file mondo--dot-el
                          (or (lm-header "package-version")
                              (lm-version))))


;;;; Customizable variables

(defgroup mondo nil
  (format "%s." mondo--summary)
  :group 'extensions
  :group 'lisp
  :link  '(emacs-library-link :tag "Lisp file" "mondo.el")
  :link  `(file-link :tag "README.org" ,mondo--readme-org)
  :link  `(url-link  :tag "Homepage"   ,mondo--homepage))

(defun mondo--cldr-common-path-guess ()
  "Search some paths where CLDR's common subdir could be."
  (pcase system-type
    ('gnu/linux (-first #'file-directory-p
                        '("/usr/local/share/unicode/cldr/common"
                          "/usr/share/unicode/cldr/common")))))

(defcustom mondo-cldr-common-path
  (or (mondo--cldr-common-path-guess)
      "Unknown: add path once you have CLDR data")
  "Path to CLDR's common subdir."
  :package-version '(mondo "0.2.0")
  :type 'string)

(defcustom mondo-title-propertize t
  "Whether to propertize the title of display buffers."
  :package-version '(mondo "0.2.0")
  :type 'boolean)

(defcustom mondo-title-color "dark turquoise"
  "The color with which to propertize display buffers' title.
Has no effect if ‘mondo-title-propertize’ is nil."
  :package-version '(mondo "0.2.0")
  :type 'string)


;;;; Other variables
;;;;; Memoized lookups

(defvar mondo--lang-parents-ht
  (h* 'parents nil)
  "A hash table to memoize parent locales.")

(defvar mondo--keys-ht
  (h* 'scripts (h*) 'languages (h*) 'territories (h*) 'subdivisions (h*))
  "A hash table to memoize key lookups.")


;;;;; Regular expressions

(defvar mondo--lansub-code-re
  (rx bos (= 3 (in "a-z")) eos)
  "Regular expression matching ambiguous code: language or subdivision.")

(defvar mondo--script-code-re
  (rx bos (= 1 (in "A-Z")) (= 3 (in "a-z")) eos)
  "Regular expression matching script code.")

(defvar mondo--langue-code-re
  (rx bos (** 2 3 (in "a-z")) (? (: "_" (* graph))) eos)
  "Regular expression matching language code.")

(defvar mondo--territ-code-re
  (rx bos (or (= 2 (in "A-Z")) (= 3 (in "0-9"))) eos)
  "Regular expression matching territory code.")

(defvar mondo--subdiv-code-re
  (rx bos (or (: (= 2 (in "a-z"))     (** 1 3 (in "0-9a-z")))
              (: (= 2 (in "A-Z")) "-" (** 1 3 (in "0-9A-Z"))))
      eos)
  "Regular expression matching subdivision code.")


;;;; Functions
;;;;; Description macro

(defmacro mondo--describe (str)
  "Describe with string STR the contents under this heading.
Think of it as a docstring for the headings of your elisp files.
For the full docstring, look for ‘orgreadme-fy-describe’ in the
package ‘orgreadme-fy’."
  (declare (indent 0))
  (unless (stringp str)
    (user-error "‘mondo--describe’ must receive a string")))


;;;;; Translate a name

(mondo--describe
  "Functions to translate to any language the name of a script, language,
territory, or subdivision. Territories, here, are not only countries,
but also regions such as North America or Middle Africa. Subdivisions
apply to each country.

Function arguments can be strings or symbols — the result is the same.")

(defun mondo-script (lang query &optional alt)
  "Name of the script QUERY in language LANG.
LANG is a language code. QUERY is a script code.
Optional arg ALT looks for an alternative name, if available."
  (mondo--ldn-key 'scripts lang query alt))

(defun mondo-langue (lang query &optional alt)
  "Name of the language QUERY in language LANG.
LANG and QUERY are both language codes.
Optional arg ALT looks for an alternative name, if available."
  (mondo--ldn-key 'languages lang query alt))

(defun mondo-territ (lang query &optional alt)
  "Name of the territory QUERY in language LANG.
LANG is a language code. QUERY is a territory code.
Optional arg ALT looks for an alternative name, if available."
  (mondo--ldn-key 'territories lang query alt))

(defun mondo-subdiv (lang query &optional alt)
  "Name of the country subdivision QUERY in language LANG.
LANG is a language code. QUERY is a country subdivision code.
Optional arg ALT looks for an alternative name, if available.

Source data's keys are dehyphenized and downcased ISO 3166-2 codes.
Yet you may also pass QUERY in standard format. So either of these:
- \\='CA-QC (standard ISO 3166-2 code)
- \\='caqc  (as stored in source data)
will give you \"Quebec\"."
  (--> (mondo--strip-hyphen-downcase query)
       (mondo--ldn-key 'subdivisions lang it alt)))


;;;;; Output a hash table

(mondo--describe
  "Functions to output a hash table of all scripts, languages, territories, or
subdivisions. Any such hash table is structured as follows:

#+begin_src emacs-lisp
  (h* KEY1 (h* \"default\" VALUE1)
      KEY2 (h* \"default\" VALUE2)
      KEY3 (h* \"default\" VALUE3a
               \"variant\" VALUE3b)
      ....     ......... ......
      KEYn (h* \"default\" VALUEn))
#+end_src

where keys and values are strings.")

(defun mondo-script-ht (lang)
  "Output hash table of all scripts in language LANG."
  (mondo--ldn-key-ht 'scripts lang))

(defun mondo-langue-ht (lang)
  "Output hash table of all languages in language LANG."
  (mondo--ldn-key-ht 'languages lang))

(defun mondo-territ-ht (lang)
  "Output hash table of all territories in language LANG."
  (mondo--ldn-key-ht 'territories lang))

(defun mondo-subdiv-ht (lang)
  "Output hash table of all subdivisions in language LANG."
  (mondo--ldn-key-ht 'subdivisions lang))


;;;;; Internal
;;;;;; Translate a name
;;;;;;; Lookups proper

;; KEY, found below frequently in functions' arguments, is a choice between
;; one of these symbols: '(scripts languages territories subdivisions).

(defun mondo--ldn-key (key lang query &optional alt)
  "Given SDIR, return name of QUERY (a KEY) in LANG.
If ALT is non-nil, try alternative name.
If not found and LANG has a parent, recursively try parents.
If still not found, return empty string."
  (let (res)
    (while (and (not res) lang)
      (setq res  (mondo--ldn-key-1 key lang query alt)
            lang (mondo--lang-parent lang)))
    (or res "")))

(defun mondo--ldn-key-1 (key lang query &optional alt)
  "Given SDIR, return name of QUERY (a KEY) in LANG.
If ALT is non-nil, try alternative name.
If not found, return nil."
  (let* ((qrys (format "%s" query))
         (htbl (mondo--ldn-key-ht key lang))
         (ghqh (h-get htbl qrys)))
    (when (h? ghqh)
      (or (when alt (h-get ghqh (format "%s" alt)))
          (h-get ghqh "default")))))


;;;;;;; Find parent locales

(defun mondo--lang-all-parents (lang)
  "List LANG and its chain of parents."
  (let ((l (format "%s" lang)))
    (unless (string= "" l)
      (--unfold (when it (cons it (mondo--lang-parent it)))
                l))))

(defun mondo--lang-parent (lang)
  "LANG's parent."
  (let* ((l (format "%s" lang))
         (p (h-get (mondo--lang-parents-ht) l)))
    (unless (equal p "root")
      (or p (when (string-match-p "_" l)
              (mondo--strip-trailing-subtag l))))))

(defun mondo--lang-parents-ht ()
  "Make hash table that maps languages to their parents.
These are the exceptional cases only."
  (mondo--with-memoization
      (h-get mondo--lang-parents-ht 'parents)
    (let ((htbl (h-new)))
      (--each (mondo--lang-parents-alist)
        (-let [(&alist 'parent 'locales) (cadr it)]
          (dolist (locale (split-string locales))
            (h-put! htbl locale parent))))
      htbl)))

(defun mondo--lang-parents-alist ()
  "Make alist of parent locales."
  (mondo--file-alist "supplemental" "supplementalData"
                     'supplementalData 'parentLocales))


;;;;;;; String modifications

(defun mondo--strip-hyphen-downcase (obj)
  "Stringify, downcase, and dehyphenize OBJ."
  (->> obj   (format "%s")   downcase
       (replace-regexp-in-string "-" "")))

(defun mondo--strip-trailing-subtag (string)
  "Remove trailing subtag, if any, from STRING.
STRING is presumed to be a _-separated language tag."
  (replace-regexp-in-string "_[^_]+\\'" "" string))

(defun mondo--strip-additional-subtags (string)
  "Remove all additional subtags, if any, from STRING.
STRING is presumed to be a _-separated language tag."
  (replace-regexp-in-string "_.*\\'" "" string))


;;;;;; Data maps
;;;;;;; Hash tables

(defun mondo--ldn-key-ht (key lang &optional complete normalized)
  "Given LANG code, return hash table of KEY, maybe COMPLETE.
If COMPLETE is nil use ‘mondo--ldn-key-ht-1’
Otherwise, use instead ‘mondo--ldn-key-ht-complete’.
If NORMALIZED is non-nil, pass the result to ‘mondo--ht-normalize’.
Normalization:
  1. makes it a proper 2D hash table, by adding an ID field
  2. fills with empty string the values of missing fields
The hash table is then ready to be converted to strictly 2D formats,
such as org table; tab- or space-separated values; or list of lists."
  (--> (if complete
           (mondo--ldn-key-ht-complete key lang)
         (mondo--ldn-key-ht-1 key lang))
       (if normalized (mondo--ht-normalize it) it)))

(defun mondo--ldn-key-ht-complete (key lang)
  "Given LANG code, return complete hash table of KEY.
Like ‘mondo--ldn-key-ht-1’, but recursively look up missing keys in all
parent locales to complete the hash table. This is done by merging
nested hash tables from the top (parentless) parent language down
its descendants, ending in LANG, thereby sequentially updating it."
  (let* ((langs (mondo--lang-all-parents lang))
         (htbls (--map (mondo--ldn-key-ht-1 key it) langs)))
    (apply #'h-mix* (nreverse htbls))))

(defun mondo--ldn-key-ht-1 (key lang)
  "Given LANG code, return hash table of KEY."
  (mondo--with-memoization
      (h-get (h-get mondo--keys-ht key) (format "%s" lang))
    (let ((htbl (h-new)))
      (--each (mondo--ldn-key-alist key lang)
        (-let* ((((&alist 'type 'alt) name) (cdr it))
                (tag (if alt (format "%s" alt) "default")))
          (h-put*! htbl type tag name)))
      htbl)))


;;;;;;;; Normalization

(defun mondo--ht-normalize (htbl &optional id dv)
  "Normalize 2D hash table HTBL using ID.
Whenever a field is missing, add it, and make the value DV.
If nil, DV defaults to the empty string.
If nil, ID defaults to \"id\"."
  (or id (setq id "id"))
  (or dv (setq dv ""))
  (let* ((fields (mondo--ht-fields htbl))
         (values (make-list (length fields) dv))
         (nvalue (h-zip-lists fields values)))
    (h--hmap key (h-mix* (h* id key) nvalue value) htbl)))

(defun mondo--ht-fields (htbl)
  "Return a list of fields found in 2D hash table HTBL.
That's the union of the keys of all values."
  (let ((vals-ht (h-new)))
    (h--each htbl (--each (h-keys value) (h-put! vals-ht it t)))
    (h-keys vals-ht)))


;;;;;;; Alists

(defun mondo--ldn-key-alist (key lang)
  "Given LANG code and KEY, walk XMLPATH and return alist.
Open corresponding lang file and return alist with the value at the
end of the path \\='localeDisplayNames \\='KEY."
  (mondo--file-alist (mondo--ldn-key-to-sdir key)
                     lang 'ldml 'localeDisplayNames key))

(defun mondo--ldn-key-to-sdir (key)
  "Given KEY, select subdirectory SDIR."
  (pcase key ('subdivisions "subdivisions") (_ "main")))


;;;;;;;; Read XML file and convert to alist

(defun mondo--file-alist (sdir fname &rest xmlpath)
  "Given SDIR and FNAME code, walk XMLPATH and return alist.
SDIR is a subdir of common. FNAME is the name of a file there without
the xml extension. Open that file and return alist with the value at the
end of XMLPATH. If file cannot be found or read, return nil."
  (mondo--check-for-common)
  (let ((file (->> mondo-cldr-common-path
                   (expand-file-name (format "%s" sdir))
                   (expand-file-name (format "%s.xml" fname))))
        (next) (res))
    (when (file-readable-p file)
      (with-temp-buffer
        (insert-file-contents file)
        (->> (delete-and-extract-region 1 (point-max))
             ;; Preliminary cleanup for easier xml parsing
             (replace-regexp-in-string "\n[\t\s]*" "")
             ;; Remove trailing spaces before <!-- deprecated -->
             (replace-regexp-in-string ">[\t\s]+<!--" "><!--")
             (insert))
        (setq res (xml-parse-region nil nil nil 'parse-dtd))
        (while xmlpath
          (setq next (--> (pop xmlpath)
                          (if (symbolp it) it (intern it)))
                res  (alist-get next res)))
        (cdr res)))))

(defun mondo--check-for-common (&optional sdir)
  "Check that ‘mondo-cldr-common-path’ is a valid path.
Alternatively, do that instead for its subdirectory SDIR."
  (let* ((mccp mondo-cldr-common-path)
         (path (if sdir (expand-file-name sdir mccp) mccp)))
    (unless (file-directory-p path)
      (error "%s: invalid CLDR path" path))))


;;;; Commands
;;;;; Translate a name

(mondo--describe
  "Interactively translate a query.

Autodetect query type: script, language, territory, or subdivision code.

Ask for language to translate that query into.

Query will be either the contents of a selected region, or whatever you
entered in the minibuffer. In the former case, the region will be replaced.")

;;;###autoload
(defun mondo-dwim ()
  "Ask for query or use selection. Ask language. Return name of query in it."
  (interactive)  (mondo--convert-dwim))

;;;###autoload
(defun mondo-region ()
  "Replace selection (a query) with its name in a language of your choice."
  (interactive)  (mondo--convert-region))

;;;###autoload
(defun mondo-ask ()
  "Ask for query and a language. Return name of query in that language."
  (interactive)  (mondo--convert-ask))


;;;;; Display in a buffer

(mondo--describe
  "Commands to show in a separate buffer, in a language of your choice, a
table with the names of scripts, languages, territories, or  subdivisions.")

;;;###autoload
(defun mondo-script-buffer ()
  "Display, in a language of your choice, the names of all scripts."
  (interactive)  (mondo--key-buffer 'scripts))

;;;###autoload
(defun mondo-langue-buffer ()
  "Display, in a language of your choice, the names of all languages."
  (interactive)  (mondo--key-buffer 'languages))

;;;###autoload
(defun mondo-territ-buffer ()
  "Display, in a language of your choice, the names of all territories."
  (interactive)  (mondo--key-buffer 'territories))

;;;###autoload
(defun mondo-subdiv-buffer ()
  "Display, in a language of your choice, the names of all subdivisions."
  (interactive)  (mondo--key-buffer 'subdivisions))


;;;;; Internal
;;;;;; Translate a name

(defun mondo--convert-dwim ()
  "Convert selected region. If none, ask."
  (if mark-active (mondo--convert-region) (mondo--convert-ask)))

(defun mondo--convert-region ()
  "Convert selected region."
  (unless mark-active (error "You must first select a region"))
  (save-excursion
    (let* ((p (point)) (m (mark))
           (obj (buffer-substring-no-properties p m))
           (mod (mondo--convert-ask obj)))
      (delete-region p m)
      (insert mod))))

(defun mondo--convert-ask (&optional query)
  "Ask what to convert and show the result."
  (unless query
    (setq query (read-string "Enter code to be translated: ")))
  (let* ((key (mondo--query->key query))
         (fun (mondo--key->fun     key))
         (lan (mondo--choose-lang  key))
         (res (funcall fun lan query)))
    (message "%s" res)))

(defun mondo--key->fun (key)
  "From KEY to conversion function."
  (pcase-exhaustive (h-as-symbol key)
    ('scripts      #'mondo-script)
    ('languages    #'mondo-langue)
    ('territories  #'mondo-territ)
    ('subdivisions #'mondo-subdiv)))

(defun mondo--query->key (query)
  "Guess QUERY type; return key symbol. Interactively disambiguate."
  (-as-> (mondo--query->key-1 query) key
         (if (eq key 'lan-or-sub)
             (mondo--lan-or-sub-p)
           key)))

(defun mondo--query->key-1 (query)
  "Guess QUERY type; return key symbol."
  (let ((case-fold-search nil)
        (q (h-as-string query)))
    (cond ((string-match-p mondo--lansub-code-re q) 'lan-or-sub)
          ((string-match-p mondo--script-code-re q) 'scripts)
          ((string-match-p mondo--langue-code-re q) 'languages)
          ((string-match-p mondo--territ-code-re q) 'territories)
          ((string-match-p mondo--subdiv-code-re q) 'subdivisions)
          (:otherwise (error "Invalid query type: %s" q)))))

(defun mondo--lan-or-sub-p ()
  "Was that a language? Or was it a subdivision?
Only needed when query has exactly three lowercase letters.

For example, the query \\='mga could be intended as either a language
lookup, in which case it'd return Middle Irish; or as a subdivision
lookup, in which case it'd return Toamasina (in Madagascar)."
  (let* ((lis1 '("Language" "Subdivision"))
         (lis2 '(languages subdivisions))
         (alis (-zip-pair lis1 lis2))
         (prmp "Ambiguous query type. Which was intended? ")
         (from  (completing-read prmp lis1)))
    (cdr (assoc from alis))))


;;;;;; Display in a buffer

(defun mondo--key-buffer (key)
  "Display names of every KEY item in a language of your choice."
  (mondo--ldn-key-buffer key (mondo--choose-lang key) 'complete))

(defun mondo--ldn-key-buffer (key lang &optional complete)
  "Return buffer with the names of every KEY item in LANG.
If COMPLETE is non-nil, recursively complete with parent locales."
  (let* ((keystring (capitalize (format "%s" key)))
         (lang-name (mondo--title-lang-name lang))
         (buff-name (format "*World's %s (%s)*" keystring lang))
         (title-str (format  "World's %s — %s (%s)\n\n"
                             keystring lang-name lang)))
    (with-help-window buff-name
      (setq-local truncate-lines t)
      (when (fboundp 'olivetti-mode) (olivetti-mode -1))
      (princ title-str)
      (princ (h->orgtbl (mondo--ldn-key-ht key lang complete 'normalized)))
      (when mondo-title-propertize
        (mondo--title-propertize title-str mondo-title-color)))
    (prog1 nil (pop-to-buffer buff-name) (forward-line))))

(defun mondo--title-propertize (str color)
  "Propertize buffer title."
  (add-face-text-property 1 (length str) `(:foreground ,color :weight bold)))

(defun mondo--title-lang-name (lang)
  "Given LANG, output suitable language name for display buffer title.
If LANG code has a name, use it; otherwise fall back to the topmost
named ascendant."
  (let* ((all (--map (mondo-langue 'en it 'long)
                     (mondo--lang-all-parents lang)))
         (1st (car all)))
    (if (equal 1st "")
        (or (--last (not (equal it "")) all)
            ;; Get name of primary language subtag in irreducible (parentless)
            ;; tags such as "bs_Cyrl" and "sr_Latn"
            (--> (mondo--strip-additional-subtags (format "%s" lang))
                 (mondo-langue 'en it 'long)))
      1st)))


;;;;;; Choose a language using minibuffer

(defun mondo--choose-lang (key)
  "Given KEY, choose language using minibuffer."
  (mondo--choose-lang-from-list
   (mondo--langs-in-sdir
    (mondo--ldn-key-to-sdir key))))

(defun mondo--choose-lang-from-list (list)
  "Choose language from LIST, using minibuffer."
  (let* ((name (--map (mondo-langue 'en it) list))
         (both (--zip-with (format "%-7s  %s" it other) list name))
         (lang (completing-read "Language (you can also type names): " both)))
    (replace-regexp-in-string " .*" "" lang)))

(defun mondo--langs-in-sdir (sdir)
  "List all language codes in subdirectory SDIR.
SDIR is under ‘mondo-cldr-common-path’, and expected to have files
named langcode.xml."
  (mondo--check-for-common sdir)
  (--> mondo-cldr-common-path
       (expand-file-name sdir it)
       (directory-files it nil (rx ".xml" eos))
       (remove "root.xml" it) ; not a language
       (-map #'file-name-sans-extension it)))


;;;;; See README

(mondo--describe
  "Commands to open mondo's README.org. Optionally, find things in it.")

;;;###autoload
(defun mondo-see-readme (&optional heading narrow)
  "Open mondo's README.org file.
Search for the file in mondo.el's directory.

If found, open it read-only.

If optional argument HEADING is passed, try to navigate to the
heading after opening it. HEADING should be a string.

If optional argument NARROW is non-nil, narrow to that heading.
This argument has no effect if HEADING is nil or not found."
  (interactive)
  (let ((readme mondo--readme-org))
    (if (file-exists-p readme)
        (let ((pr (make-progress-reporter
                   (format "Opening %s ... "
                           (abbreviate-file-name readme)))))
          (find-file-read-only readme)
          (when heading
            (mondo--goto-org-heading heading narrow))
          (progress-reporter-done pr))
      (message "Couldn't find %s's README.org" mondo--name))))

;;;###autoload
(defun mondo-see-news ()
  "See the News in mondo's README.org file."
  (interactive)
  (mondo-see-readme "News" 'narrow)
  (mondo--display-org-subtree))


;;;;;; Internal

(defun mondo--display-org-subtree ()
  "Selectively display org subtree."
  (let ((cmds '( outline-hide-subtree outline-show-children
                 outline-next-heading outline-show-branches)))
    (and (equal (mapcar #'fboundp cmds) '(t t t t))
         (mapc #'funcall cmds))))

(defun mondo--goto-org-heading (heading &optional narrow)
  "Navigate to org HEADING and optionally NARROW to it."
  (let* ((hrx (format "^[*]+ %s" heading))
         (pos (save-match-data
                (save-excursion
                  (save-restriction
                    (widen)  (goto-char (point-max))
                    (re-search-backward hrx nil t 1))))))
    (when pos
      (widen)  (goto-char pos)  (recenter-top-bottom 1)
      (and (fboundp 'org-narrow-to-subtree) narrow (org-narrow-to-subtree))
      (and (fboundp 'outline-show-subtree)         (outline-show-subtree))
      (and (fboundp 'org-flag-drawer) (save-excursion (forward-line 1)
                                                      (org-flag-drawer t))))))


;;;; Wrapping up

(provide 'mondo)

;; Local Variables:
;; coding:                     utf-8
;; indent-tabs-mode:           nil
;; sentence-end-double-space:  nil
;; outline-regexp:             ";;;;* "
;; End:

;;; mondo.el ends here
