;;; examples.el --- Examples/tests for Mondo  -*- lexical-binding: t -*-

;; SPDX-FileCopyrightText: © flandrew <https://flandrew.srht.site/listful>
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

;; NOTICE
;;
;; This file includes usage examples. These examples illustrate usage of Emacs
;; Lisp functions provided by the Emacs package of which this file is part.
;;
;; These functions perform lookups in XML data files ("Data Files") that are
;; distributed by the Unicode Consortium's Common Locale Data Repository (CLDR).
;; These XML data files are NOT themselves distributed with this Emacs package.
;;
;; The outputs of these lookup functions (i.e. the result of their evaluation)
;; appear in usage examples as text strings. These strings are therefore small,
;; selective extractions from those XML data files, of whose contents they
;; represent but a tiny fraction.
;;
;; It's unclear whether this collection of examples' outputs could in itself be
;; construed as some sort of partial distribution of CLDR's "Data Files". If
;; not, then no further copyright or license applies. If, however, these outputs
;; do indeed constitute a partial distribution of CLDR's "Data Files", then the
;; copyright and license information applicable to the collection of examples'
;; outputs — i.e. applicable only to the examples' evaluation results, which
;; typically appear after evaluation arrows ("=>") — should be the following:
;;
;; SPDX-FileCopyrightText: © 1991-2023 Unicode, Inc.
;; SPDX-License-Identifier: Unicode-3.0
;;
;;
;; In case more information becomes available that sheds light on this matter,
;; the package's author may modify or remove this notice.
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Commentary:
;;
;; Examples-slash-regression-tests for Mondo functions.

;;;; Running the tests
;;
;;;;; From here
;;
;; 1. (eval-buffer)               ;<--C-x C-e
;;
;; 2. then either:
;;       M-x mondo-dev-run-all-tests
;;
;;    or:
;;       M-x ert                  ; then add:  "^mondo-.*"
;;
;;    or:
;;      (ert "^mondo-.*")         ;<--C-x C-e
;;
;;    (See variable ‘ert-select-tests’ for other selectors, such as :new,
;;    :failed, etc.)
;;
;;;;; From the command line
;;
;; At the root folder of Mondo, execute:
;;
;;   ./run-tests.sh
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



;;; Code:
;;;; Libraries

(require 'exemplify-ert)
(require 'dash)
(require 'ert)
(require 'f)
(require 'mondo
         (->> (f-this-file)  f-parent  f-parent
              (f-expand "mondo")))


;;;; Commands

(defun mondo-dev-run-all-tests ()
  "Run interactively all available ERT tests for mondo."
  (interactive)
  (ert-run-tests-interactively "^mondo-.*"))


;;;; Examples

(message "‘mondo-cldr-common-path’ is %s" mondo-cldr-common-path)

;; >>> NOTE <<<
;; The more recent the CLDR version used, the more accurate the results are
;; expected to be, since the translations in their database are frequently
;; corrected and updated. This also means that you may see some tests here
;; fail depending on which CLDR version you have on your system.

;;;;; Translate a name

(exemplify-ert mondo-script
  ;;;; Arguments can be passed as either symbol or string (same result)
  (mondo-script 'en  'Hang)  => "Hangul"
  (mondo-script "en" 'Hang)  => "Hangul"
  (mondo-script 'en  "Hang") => "Hangul"
  (mondo-script "en" "Hang") => "Hangul"

  ;;;; Some scripts have alternative names, available as optional 3rd arg
  (mondo-script 'en  'Hans)                => "Simplified"
  (mondo-script 'en  'Hans  'stand-alone)  => "Simplified Han"
  (mondo-script "en" "Hant" "stand-alone") => "Traditional Han"

  ;;;; Default names
  (mondo-script 'ar 'Egyp) => "الهيروغليفية"
  (mondo-script 'ar 'Phnx) => "الفينيقية"
  (mondo-script 'bn 'Beng) => "বাংলা"
  (mondo-script 'bo 'Tibt) => "བོད་ཡིག་"
  (mondo-script 'da 'Hrkt) => "japanske skrifttegn"
  (mondo-script 'de 'Hrkt) => "Japanische Silbenschrift"
  (mondo-script 'el 'Grek) => "Ελληνικό"
  (mondo-script 'el 'Latn) => "Λατινικό"
  (mondo-script 'es 'Hrkt) => "silabarios japoneses"
  (mondo-script 'es 'Cyrs) => "cirílico del antiguo eslavo eclesiástico"
  (mondo-script 'en 'Armi) => "Imperial Aramaic"
  (mondo-script 'en 'Bali) => "Balinese"
  (mondo-script 'en 'Bopo) => "Bopomofo"
  (mondo-script 'en 'Brai) => "Braille"
  (mondo-script 'en 'Cans) => "Unified Canadian Aboriginal Syllabics"
  (mondo-script 'en 'Cyrl) => "Cyrillic"
  (mondo-script 'en 'Cyrs) => "Old Church Slavonic Cyrillic"
  (mondo-script 'en 'Deva) => "Devanagari"
  (mondo-script 'en 'Egyp) => "Egyptian hieroglyphs"
  (mondo-script 'en 'Hanb) => "Han with Bopomofo"
  (mondo-script 'en 'Hrkt) => "Japanese syllabaries"
  (mondo-script 'en 'Java) => "Javanese"  ; ꦗꦮ <-- real Java script!
  (mondo-script 'en 'Latn) => "Latin"
  (mondo-script 'en 'Linb) => "Linear B"
  (mondo-script 'en 'Maya) => "Mayan hieroglyphs"
  (mondo-script 'en 'Phnx) => "Phoenician"
  (mondo-script 'en 'Tfng) => "Tifinagh"
  (mondo-script 'en 'Tibt) => "Tibetan"
  (mondo-script 'en 'Zmth) => "Mathematical Notation"
  (mondo-script 'en 'Zsye) => "Emoji"
  (mondo-script 'fr 'Cans) => "syllabaire autochtone canadien unifié"
  (mondo-script 'fr 'Hrkt) => "katakana ou hiragana"
  (mondo-script 'fr 'Latn) => "latin"
  (mondo-script 'fr 'Xsux) => "cunéiforme suméro-akkadien"
  (mondo-script 'he 'Hebr) => "עברי"
  (mondo-script 'he 'Hrkt) => "הברתי יפני"
  (mondo-script 'he 'Latn) => "לטיני"
  (mondo-script 'hy 'Armn) => "հայկական"
  (mondo-script 'ii 'Yiii) => "ꆈꌠꁱꂷ"
  (mondo-script 'ka 'Geok) => "ხუცური"
  (mondo-script 'ka 'Geor) => "ქართული"
  (mondo-script 'hi 'Deva) => "देवनागरी"
  (mondo-script 'hi 'Latn) => "लैटिन"
  (mondo-script 'pa 'Deva) => "ਦੇਵਨਾਗਰੀ"
  (mondo-script 'pa 'Guru) => "ਗੁਰਮੁਖੀ"
  (mondo-script 'ko 'Hang) => "한글"   ; Hangul
  (mondo-script 'ko 'Hani) => "한자"   ; Hanja
  (mondo-script 'ja 'Hani) => "漢字"   ; Kanji
  (mondo-script 'ja 'Hrkt) => "仮名"
  (mondo-script 'ja 'Hira) => "ひらがな"
  (mondo-script 'ja 'Kana) => "カタカナ"
  (mondo-script 'ja 'Jpan) => "日本語の文字"
  (mondo-script 'ja 'Hans) => "簡体字"
  (mondo-script 'ja 'Hant) => "繁体字"
  (mondo-script 'ja 'Hanb) => "漢語注音字母"
  (mondo-script 'ja 'Bopo) => "注音字母"
  (mondo-script 'ja 'Hang) => "ハングル"
  (mondo-script 'ja 'Latn) => "ラテン文字"
  (mondo-script 'ru 'Cyrl) => "кириллица"
  (mondo-script 'ru 'Latn) => "латиница"
  (mondo-script 'uk 'Cyrl) => "кирилиця"
  (mondo-script 'uk 'Latn) => "латиниця"
  (mondo-script 'vi 'Latn) => "Chữ La tinh"
  (mondo-script 'vi 'Hrkt) => "Bảng ký hiệu âm tiết Tiếng Nhật"
  (mondo-script 'zh 'Hani) => "汉字"
  (mondo-script 'zh 'Hans) => "简体"
  (mondo-script 'zh 'Hant) => "繁体"

  ;;;; When not found, either fall back or fail gracefully
  (mondo-script 'en 'Hrkt 'foo) => "Japanese syllabaries"  ; ignore 'foo
  (mondo-script 'en 'Fooo)      => ""
  (mondo-script 'fu 'Kana)      => ""
  (mondo-script 'fu 'Fooo)      => ""
  (mondo-script 'fu 'Fooo 'foo) => ""

  ;;;; Language varieties fall back to parents when not found
  (mondo-script 'en_AU 'Beng) => "Bengali"
  (mondo-script 'en_GB 'Beng) => "Bangla"  ;| fall back to primary ('en)
  (mondo-script 'en_KR 'Beng) => "Bangla"  ;|
  (mondo-script 'en    'Beng) => "Bangla")

(exemplify-ert mondo-langue
  ;;;; Arguments can be passed as either symbol or string (same result)
  (mondo-langue 'en  'zu)  => "Zulu"
  (mondo-langue "en" 'zu)  => "Zulu"
  (mondo-langue 'en  "zu") => "Zulu"
  (mondo-langue "en" "zu") => "Zulu"

  ;;;; Some languages have alternative names, available as optional 3rd arg
  (mondo-langue 'en  'en_GB)          => "British English"
  (mondo-langue 'en  'en_GB   'short) => "UK English"
  (mondo-langue 'en  'se)             => "Northern Sami"
  (mondo-langue 'en  'sma)            => "Southern Sami"
  (mondo-langue 'en  'se       'menu) => "Sami, Northern"
  (mondo-langue 'en  'sma      'menu) => "Sami, Southern"
  (mondo-langue 'en  'yue)            => "Cantonese"
  (mondo-langue 'en  'yue      'menu) => "Chinese, Cantonese"
  (mondo-langue 'en  'zh)             => "Chinese"
  (mondo-langue 'en  'zh       'long) => "Mandarin Chinese"
  (mondo-langue 'en  'zh       'menu) => "Chinese, Mandarin"
  (mondo-langue 'en  'zh_Hans)        => "Simplified Chinese"
  (mondo-langue 'en  'zh_Hans  'long) => "Simplified Mandarin Chinese"
  (mondo-langue 'zh  'zh)             => "中文"
  (mondo-langue 'zh  'zh       'menu) => "普通话"
  (mondo-langue 'zh  'zh_Hans)        => "简体中文"

  ;;;; Default names
  (mondo-langue 'de  'de)     => "Deutsch"
  (mondo-langue 'de  'de_CH)  => "Schweizer Hochdeutsch"
  (mondo-langue 'de  'bar)    => "Bairisch"
  (mondo-langue 'en  'chr)    => "Cherokee"
  (mondo-langue 'en  'csw)    => "Swampy Cree"
  (mondo-langue 'en  'ikt)    => "Western Canadian Inuktitut"
  (mondo-langue 'en  'cy)     => "Welsh"
  (mondo-langue 'en  'de)     => "German"
  (mondo-langue 'en  'de_CH)  => "Swiss High German"
  (mondo-langue 'en  'en_AU)  => "Australian English"
  (mondo-langue 'en  'es_MX)  => "Mexican Spanish"
  (mondo-langue 'en  'nl)     => "Dutch"
  (mondo-langue 'en  'nl_BE)  => "Flemish"
  (mondo-langue 'en  'eo)     => "Esperanto"
  (mondo-langue 'en  'ff)     => "Fulah"
  (mondo-langue 'en  'ii)     => "Sichuan Yi"
  (mondo-langue 'en  'iu)     => "Inuktitut"
  (mondo-langue 'en  'ja)     => "Japanese"
  (mondo-langue 'en  'jam)    => "Jamaican Creole English"
  (mondo-langue 'en  'pcm)    => "Nigerian Pidgin"
  (mondo-langue 'pcm 'pcm)    => "Naijíriá Píjin"
  (mondo-langue 'en  'lou)    => "Louisiana Creole"
  (mondo-langue 'en  'lzh)    => "Literary Chinese"
  (mondo-langue 'en  'yue)    => "Cantonese"
  (mondo-langue 'en  'hr)     => "Croatian"
  (mondo-langue 'en  'sh)     => "Serbo-Croatian"
  (mondo-langue 'en  'sr)     => "Serbian"
  (mondo-langue 'en  'sr_ME)  => "Montenegrin"
  (mondo-langue 'en  'st)     => "Southern Sotho"
  (mondo-langue 'en  'sw)     => "Swahili"
  (mondo-langue 'en  'sw_CD)  => "Congo Swahili"
  (mondo-langue 'en  'eu)     => "Basque"
  (mondo-langue 'eu  'eu)     => "euskara"
  (mondo-langue 'en  'es_419) => "Latin American Spanish"     ;| Wikipedia:
  (mondo-langue 'es  'es_419) => "español latinoamericano"    ;| "UN M49"
  (mondo-langue 'fr  'es_419) => "espagnol d’Amérique latine" ;|
  (mondo-langue 'fr  'ase)    => "langue des signes américaine"
  (mondo-langue 'fr  'fr)     => "français"
  (mondo-langue 'fr  'fr_CA)  => "français canadien"
  (mondo-langue 'fr  'fr_CH)  => "français suisse"
  (mondo-langue 'fr  'jam)    => "créole jamaïcain"
  (mondo-langue 'fr  'lzh)    => "chinois littéraire"
  (mondo-langue 'fr  'frp)    => "francoprovençal"
  (mondo-langue 'fr  'lij)    => "ligure"
  (mondo-langue 'fr  'oc)     => "occitan"
  (mondo-langue 'fr  'br)     => "breton"
  (mondo-langue 'br  'br)     => "brezhoneg"
  (mondo-langue 'hi  'en)     => "अंग्रेज़ी"
  (mondo-langue 'hi  'hi)     => "हिन्दी"
  (mondo-langue 'hi  'sa)     => "संस्कृत"
  (mondo-langue 'ii  'ii)     => "ꆈꌠꉙ"
  (mondo-langue 'id  'id)     => "Indonesia"
  (mondo-langue 'id  'fil)    => "Filipino"
  (mondo-langue 'id  'tl)     => "Tagalog"
  (mondo-langue 'id  'ms)     => "Melayu"
  (mondo-langue 'id  'de)     => "Jerman"
  (mondo-langue 'id  'fr)     => "Prancis"
  (mondo-langue 'id  'en)     => "Inggris"
  (mondo-langue 'it  'en)     => "inglese"
  (mondo-langue 'it  'it)     => "italiano"
  (mondo-langue 'it  'egl)    => "emiliano"
  (mondo-langue 'it  'fur)    => "friulano"
  (mondo-langue 'it  'nap)    => "napoletano"
  (mondo-langue 'it  'rgn)    => "romagnolo"
  (mondo-langue 'it  'scn)    => "siciliano"
  (mondo-langue 'it  'lzh)    => "cinese classico"
  (mondo-langue 'ja  'lzh)    => "漢文"
  (mondo-langue 'ja  'zh)     => "中国語"
  (mondo-langue 'ja  'en)     => "英語"
  (mondo-langue 'lb  'lb)     => "Lëtzebuergesch"
  (mondo-langue 'nl  'nl)     => "Nederlands"
  (mondo-langue 'nl  'nl_BE)  => "Vlaams"
  (mondo-langue 'no  'nb)     => "norsk bokmål"
  (mondo-langue 'no  'nn)     => "norsk nynorsk"
  (mondo-langue 'sw  'en)     => "Kiingereza"
  (mondo-langue 'tr  'en)     => "İngilizce"
  (mondo-langue 'tr  'sw)     => "Svahili dili"
  (mondo-langue 'tr  'tr)     => "Türkçe"
  (mondo-langue 'zh  'en)     => "英语"
  (mondo-langue 'zh_Hant 'en) => "英文"

  ;;;; When not found, either fall back or fail gracefully
  (mondo-langue 'en 'lzh 'foo) => "Literary Chinese"  ; ignore 'foo
  (mondo-langue 'en 'fu)       => ""
  (mondo-langue 'fu 'en)       => ""
  (mondo-langue 'fu 'fu)       => ""

  ;;;; Language varieties fall back to parents when not found
  (mondo-langue 'en_AU 'en_US)        => "United States English"
  (mondo-langue 'en_KR 'en_US)        => "American English" ; fall back to 'en
  (mondo-langue 'en    'en_US)        => "American English"
  (mondo-langue 'en_KR 'en_US 'short) => "US English"       ; fall back to 'en
  (mondo-langue 'en    'en_US 'short) => "US English")

(exemplify-ert mondo-territ
  ;;;; Arguments can be passed as either symbol or string (same result)
  (mondo-territ 'es  'NL)  => "Países Bajos"
  (mondo-territ "es" 'NL)  => "Países Bajos"
  (mondo-territ 'es  "NL") => "Países Bajos"
  (mondo-territ "es" "NL") => "Países Bajos"

  ;;;; World regions have numeric codes
  (mondo-territ 'en   001)  => "" ; Nope — not as a number. Symbol or string:
  (mondo-territ 'en '\001)  => "world"
  (mondo-territ 'en  "001") => "world"
  (mondo-territ 'fr  "001") => "Monde"
  (mondo-territ 'it  "001") => "Mondo"
  (mondo-territ 'eo  "001") => "Mondo"
  (mondo-territ 'ja  "001") => "世界"
  (mondo-territ 'en  "017") => "Middle Africa"
  (mondo-territ 'fr  "017") => "Afrique centrale"
  (mondo-territ 'ja  "017") => "中部アフリカ"
  (mondo-territ 'en  "019") => "Americas"
  (mondo-territ 'fr  "019") => "Amériques"
  (mondo-territ 'ja  "019") => "アメリカ大陸"

  ;;;; Some places have alternative names, available as optional 3rd arg
  (mondo-territ 'de  'CI)          => "Côte d’Ivoire" ; official name
  (mondo-territ 'de  'CI 'variant) => "Elfenbeinküste"
  (mondo-territ 'de  'US)          => "Vereinigte Staaten"
  (mondo-territ 'de  'US 'short)   => "USA"
  (mondo-territ "de" "US" "short") => "USA"

  ;;;; Default names
  (mondo-territ 'agq 'CD) => "Dɛ̀mùkàlatì Lèkpubèlè è Kuŋgù"
  (mondo-territ 'am  'CF) => "ማዕከላዊ አፍሪካ ሪፑብሊክ"
  (mondo-territ 'bg  'AS) => "Американска Самоа"
  (mondo-territ 'br  'DE) => "Alamagn"
  (mondo-territ 'chr 'US) => "ᏌᏊ ᎢᏳᎾᎵᏍᏔᏅ ᏍᎦᏚᎩ"
  (mondo-territ 'cs  'CF) => "Středoafrická republika"
  (mondo-territ 'da  'EU) => "Den Europæiske Union"
  (mondo-territ 'de  'CX) => "Weihnachtsinsel"
  (mondo-territ 'dz  'EU) => "ཡུ་རོབ་གཅིག་བསྡོམས་ཚོགས་པ"
  (mondo-territ 'el  'GE) => "Γεωργία"
  (mondo-territ 'en  'CF) => "Central African Republic"
  (mondo-territ 'eo  'VG) => "Britaj Virgulininsuloj"
  (mondo-territ 'et  'DE) => "Saksamaa"
  (mondo-territ 'eu  'DO) => "Dominikar Errepublika"
  (mondo-territ 'eu  'EU) => "Europar Batasuna"
  (mondo-territ 'fi  'CF) => "Keski-Afrikan tasavalta"
  (mondo-territ 'fil 'KR) => "Timog Korea"
  (mondo-territ 'fo  'FO) => "Føroyar"
  (mondo-territ 'fo  'VI) => "Sambandsríki Amerikas Jomfrúoyggjar"
  (mondo-territ 'fr  'TF) => "Terres australes françaises"
  (mondo-territ 'ga  'IM) => "Oileán Mhanann"
  (mondo-territ 'gd  'IM) => "Eilean Mhanainn"
  (mondo-territ 'gv  'IM) => "Ellan Vannin"
  (mondo-territ 'he  'SK) => "סלובקיה"
  (mondo-territ 'hi  'AU) => "ऑस्ट्रेलिया"
  (mondo-territ 'hu  'TF) => "Francia Déli Területek"
  (mondo-territ 'hy  'US) => "Միացյալ Նահանգներ"
  (mondo-territ 'id  'VG) => "Kepulauan Virgin Britania Raya"
  (mondo-territ 'ii  'CN) => "ꍏꇩ"
  (mondo-territ 'is  'CF) => "Mið-Afríkulýðveldið"
  (mondo-territ 'ja  'MG) => "マダガスカル"
  (mondo-territ 'ka  'GR) => "საბერძნეთი"
  (mondo-territ 'kl  'GL) => "Kalaallit Nunaat"
  (mondo-territ 'ko  'VN) => "베트남"
  (mondo-territ 'lo  'GS) => "ໝູ່ເກາະ ຈໍເຈຍຕອນໃຕ້ ແລະ ແຊນວິດຕອນໃຕ້"
  (mondo-territ 'mg  'CF) => "Repoblika Ivon’Afrika"
  (mondo-territ 'mk  'MK) => "Северна Македонија"
  (mondo-territ 'ml  'IN) => "ഇന്ത്യ"
  (mondo-territ 'mn  'CF) => "Төв Африкийн Бүгд Найрамдах Улс"
  (mondo-territ 'mt  'VG) => "il-Gżejjer Verġni Brittaniċi"
  (mondo-territ 'my  'VI) => "ယူအက်စ် ဗာဂျင်း ကျွန်းစု"
  (mondo-territ 'nl  'CF) => "Centraal-Afrikaanse Republiek"
  (mondo-territ 'nn  'VI) => "Dei amerikanske Jomfruøyane"
  (mondo-territ 'or  'IE) => "ଆୟରଲ୍ୟାଣ୍ଡ"
  (mondo-territ 'pl  'UM) => "Dalekie Wyspy Mniejsze Stanów Zjednoczonych"
  (mondo-territ 'pt  'CF) => "República Centro-Africana"
  (mondo-territ 'ro  'TF) => "Teritoriile Australe și Antarctice Franceze"
  (mondo-territ 'ru  'FM) => "Федеративные Штаты Микронезии"
  (mondo-territ 'si  'LK) => "ශ්‍රී ලංකාව"
  (mondo-territ 'sq  'GS) => "Xhorxha Jugore dhe Ishujt Senduiçë të Jugut"
  (mondo-territ 'sr  'RS) => "Србија"
  (mondo-territ 'sv  'VC) => "S:t Vincent och Grenadinerna"
  (mondo-territ 'sw  'GB) => "Ufalme wa Muungano"
  (mondo-territ 'ta  'VC) => "செயின்ட் வின்சென்ட் & கிரெனடைன்ஸ்"
  (mondo-territ 'th  'GB) => "สหราชอาณาจักร"
  (mondo-territ 'tr  'US) => "Amerika Birleşik Devletleri"
  (mondo-territ 'uk  'SH) => "Острів Святої Єлени"
  (mondo-territ 'vai 'LR) => "ꕞꔤꔫꕩ"
  (mondo-territ 'vai 'ZA) => "ꕉꔱꔸꕪ ꗛꔤ ꔒꘋꗣ ꗏ ꕸꖃꔀ"
  (mondo-territ 'vi  'US) => "Hoa Kỳ"
  (mondo-territ 'wo  'ZA) => "Afrik di Sid"
  (mondo-territ 'yo  'ZA) => "Gúúṣù Áfíríkà"
  (mondo-territ 'zh  'GB) => "英国"
  (mondo-territ 'ff_Adlm 'BF) => "𞤄𞤵𞤪𞤳𞤭𞤲𞤢 𞤊𞤢𞤧𞤮𞥅"
  (mondo-territ 'ff_Adlm 'ML) => "𞤃𞤢𞥄𞤤𞤭"

  ;;;; When not found, either fall back or fail gracefully
  (mondo-territ 'en 'FR 'foo) => "France"  ; ignore 'foo
  (mondo-territ 'en 'FU)      => ""
  (mondo-territ 'fu 'GB)      => ""
  (mondo-territ 'fu 'FU)      => ""

  ;;;; Language varieties fall back to parents when not found
  (mondo-territ 'fr_CA 'MP) => "Mariannes du Nord"
  (mondo-territ 'fr_FR 'MP) => "Îles Mariannes du Nord"  ; fall back to 'fr
  (mondo-territ 'fr    'MP) => "Îles Mariannes du Nord"
  (mondo-territ 'zh_Hant_HK 'JP) => "日本" ;| the 3 fall back to 'zh
  (mondo-territ 'zh_Hant_TW 'JP) => "日本" ;|
  (mondo-territ 'zh_Hant    'JP) => "日本" ;|
  (mondo-territ 'zh         'JP) => "日本" ;
  (mondo-territ 'zh_Hant_HK 'EC) => "厄瓜多爾"
  (mondo-territ 'zh_Hant_TW 'EC) => "厄瓜多"  ; fall back to 'zh_Hant
  (mondo-territ 'zh_Hant    'EC) => "厄瓜多"
  (mondo-territ 'zh         'EC) => "厄瓜多尔"
  (mondo-territ 'zh_Hant_HK 'CI) => "科特迪瓦"
  (mondo-territ 'zh_Hant_TW 'CI) => "象牙海岸" ; fall back to 'zh_Hant
  (mondo-territ 'zh_Hant    'CI) => "象牙海岸"
  (mondo-territ 'zh         'CI) => "科特迪瓦")

(exemplify-ert mondo-subdiv
  ;;;; Arguments can be passed as either symbol or string (same result)
  (mondo-subdiv 'sr_Latn  'usnc)  => "Severna Karolina"
  (mondo-subdiv "sr_Latn" 'usnc)  => "Severna Karolina"
  (mondo-subdiv 'sr_Latn  "usnc") => "Severna Karolina"
  (mondo-subdiv "sr_Latn" "usnc") => "Severna Karolina"

  ;;;; Source data's keys are dehyphenized and downcased ISO 3166-2 codes
  ;;;; Yet you may use standard ISO 3166-2 format instead (same result)
  (mondo-subdiv 'sr 'usnc)   => "Северна Каролина"
  (mondo-subdiv 'sr 'US-NC)  => "Северна Каролина"
  (mondo-subdiv 'bg 'bevov)  => "Източна Фландрия"
  (mondo-subdiv 'bg 'BE-VOV) => "Източна Фландрия"
  (mondo-subdiv 'ca 'ad07)   => "Andorra la Vella"
  (mondo-subdiv 'ca 'AD-07)  => "Andorra la Vella"
  (format "Toto, I've a feeling we're not in %s anymore."
          (mondo-subdiv 'en "US-KS"))
  => "Toto, I've a feeling we're not in Kansas anymore."

  ;;;; Default names
  ;;;;; 🇺🇸 South Carolina (🏴󠁵󠁳󠁳󠁣󠁿) in several languages
  (mondo-subdiv 'af  'ussc) => "Suid-Carolina"
  (mondo-subdiv 'am  'ussc) => "ሳውዝ ካሮላይና"
  (mondo-subdiv 'ar  'ussc) => "كارولاينا الجنوبية"
  (mondo-subdiv 'az  'ussc) => "Cənubi Karolina"
  (mondo-subdiv 'be  'ussc) => "Штат Паўднёвая Караліна"
  (mondo-subdiv 'bg  'ussc) => "Южна Каролина"
  (mondo-subdiv 'bn  'ussc) => "সাউথ ক্যারোলাইনা"
  (mondo-subdiv 'bs  'ussc) => "Južna Karolina"
  (mondo-subdiv 'ca  'ussc) => "Carolina del Sud"
  (mondo-subdiv 'cs  'ussc) => "Jižní Karolína"
  (mondo-subdiv 'cy  'ussc) => "De Carolina"
  (mondo-subdiv 'el  'ussc) => "Νότια Καρολίνα"
  (mondo-subdiv 'en  'ussc) => "South Carolina"
  (mondo-subdiv 'es  'ussc) => "Carolina del Sur"
  (mondo-subdiv 'et  'ussc) => "Lõuna-Carolina"
  (mondo-subdiv 'eu  'ussc) => "Hego Carolina"
  (mondo-subdiv 'fa  'ussc) => "کارولینای جنوبی"
  (mondo-subdiv 'fi  'ussc) => "Etelä-Carolina"
  (mondo-subdiv 'fr  'ussc) => "Caroline du Sud"
  (mondo-subdiv 'ga  'ussc) => "Carolina Theas"
  (mondo-subdiv 'gl  'ussc) => "Carolina do Sur"
  (mondo-subdiv 'gu  'ussc) => "સાઉથ કેરોલિના"
  (mondo-subdiv 'he  'ussc) => "קרוליינה הדרומית"
  (mondo-subdiv 'hi  'ussc) => "दक्षिणी केरोलाइना"
  (mondo-subdiv 'hr  'ussc) => "Južna Karolina"
  (mondo-subdiv 'hu  'ussc) => "Dél-Karolina"
  (mondo-subdiv 'hy  'ussc) => "Հարավային Կարոլինա"
  (mondo-subdiv 'id  'ussc) => "Carolina Selatan"
  (mondo-subdiv 'ig  'ussc) => "Nleda anyanwu Kàròlina"
  (mondo-subdiv 'is  'ussc) => "Suður-Karólína"
  (mondo-subdiv 'it  'ussc) => "Carolina del Sud"
  (mondo-subdiv 'ja  'ussc) => "サウスカロライナ州"
  (mondo-subdiv 'ka  'ussc) => "სამხრეთი კაროლინა"
  (mondo-subdiv 'kk  'ussc) => "Оңтүстік Каролина"
  (mondo-subdiv 'kn  'ussc) => "ದಕ್ಷಿಣ ಕೆರೊಲಿನಾ"
  (mondo-subdiv 'ko  'ussc) => "사우스캐롤라이나 주"
  (mondo-subdiv 'lt  'ussc) => "Pietų Karolina"
  (mondo-subdiv 'lv  'ussc) => "Dienvidkarolīna"
  (mondo-subdiv 'mk  'ussc) => "Јужна Каролина"
  (mondo-subdiv 'ml  'ussc) => "തെക്കൻ കരൊലൈന"
  (mondo-subdiv 'mr  'ussc) => "साउथ कॅरोलिना"
  (mondo-subdiv 'ms  'ussc) => "Carolina Selatan"
  (mondo-subdiv 'my  'ussc) => "တောင်ကယ်ရိုလိုင်းနားပြည်နယ်"
  (mondo-subdiv 'ne  'ussc) => "साउथ क्यारोलाइना"
  (mondo-subdiv 'no  'ussc) => "Sør-Carolina"
  (mondo-subdiv 'pa  'ussc) => "ਦੱਖਣੀ ਕੈਰੋਲੀਨਾ"
  (mondo-subdiv 'pl  'ussc) => "Karolina Południowa"
  (mondo-subdiv 'pt  'ussc) => "Carolina do Sul"
  (mondo-subdiv 'ro  'ussc) => "Carolina de Sud"
  (mondo-subdiv 'ru  'ussc) => "Южная Каролина"
  (mondo-subdiv 'si  'ussc) => "දකුණු කැරොලිනා"
  (mondo-subdiv 'sk  'ussc) => "Južná Karolína"
  (mondo-subdiv 'sl  'ussc) => "Južna Karolina"
  (mondo-subdiv 'sr  'ussc) => "Јужна Каролина"
  (mondo-subdiv 'ta  'ussc) => "தென் கரொலைனா"
  (mondo-subdiv 'te  'ussc) => "దక్షిణ కరొలినా"
  (mondo-subdiv 'th  'ussc) => "รัฐเซาท์แคโรไลนา"
  (mondo-subdiv 'tr  'ussc) => "Güney Karolina"
  (mondo-subdiv 'ru  'ussc) => "Южная Каролина"
  (mondo-subdiv 'uk  'ussc) => "Південна Кароліна"
  (mondo-subdiv 'yue 'ussc) => "南卡羅萊納州"
  (mondo-subdiv 'ur  'ussc) => "جنوبی کیرولینا"
  (mondo-subdiv 'uz  'ussc) => "Janubiy Karolina"
  (mondo-subdiv 'vi  'ussc) => "Nam Carolina"
  (mondo-subdiv 'yo  'ussc) => "Gúúsù Carolina"
  (mondo-subdiv 'zh  'ussc) => "南卡罗来纳州"

  ;;;;; 🇫🇷 Provence-Alpes-Côte d’Azur in several languages
  (mondo-subdiv 'ar  'frpac) => "بروفنس ألب كوت دازور"
  (mondo-subdiv 'az  'frpac) => "Provans-Alp-Kot d’Azur"
  (mondo-subdiv 'be  'frpac) => "Праванс-Альпы-Лазурны бераг"
  (mondo-subdiv 'bg  'frpac) => "Прованс-Алпи-Лазурен бряг"
  (mondo-subdiv 'bn  'frpac) => "প্রোভঁস-আল্প-কোত দাজ্যুর"
  (mondo-subdiv 'ca  'frpac) => "Provença – Alps – Costa Blava"
  (mondo-subdiv 'el  'frpac) => "Προβηγκία-Άλπεις-Κυανή Ακτή"
  (mondo-subdiv 'en  'frpac) => "Provence-Alpes-Côte-d’Azur"
  (mondo-subdiv 'es  'frpac) => "Provenza-Alpes-Costa Azul"
  (mondo-subdiv 'fa  'frpac) => "پروانس آلپ‌-کوت دازور"
  (mondo-subdiv 'fr  'frpac) => "Provence-Alpes-Côte d’Azur"
  (mondo-subdiv 'he  'frpac) => "פרובאנס-אלפ-קוט ד׳אזור"
  (mondo-subdiv 'hi  'frpac) => "प्रोवेंस-एल्पस-कोट डी‘आज़ुर"
  (mondo-subdiv 'hr  'frpac) => "Provansa-Alpe-Azurna obala"
  (mondo-subdiv 'hy  'frpac) => "Պրովանս-Ալպեր-Լազուր ափ"
  (mondo-subdiv 'it  'frpac) => "Provenza-Alpi-Costa Azzurra"
  (mondo-subdiv 'ka  'frpac) => "პროვანსი-ალპები-ლაჟვარდოვანი ნაპირი"
  (mondo-subdiv 'ko  'frpac) => "프로방스알프코트다쥐르"
  (mondo-subdiv 'lt  'frpac) => "Provansas-Alpės-Žydrasis Krantas"
  (mondo-subdiv 'lv  'frpac) => "Provansa-Alpi-Azūra Krasts"
  (mondo-subdiv 'mk  'frpac) => "Прованса-Алпи-Азурен Брег"
  (mondo-subdiv 'mr  'frpac) => "प्रोव्हाँस-आल्प-कोत देझ्युर"
  (mondo-subdiv 'pa  'frpac) => "ਪ੍ਰੋਵਾਂਸ-ਆਲਪ-ਅਸਮਾਨੀ ਤਟ"
  (mondo-subdiv 'pl  'frpac) => "Prowansja-Alpy-Lazurowe Wybrzeże"
  (mondo-subdiv 'pt  'frpac) => "Provença-Alpes-Costa Azul"
  (mondo-subdiv 'ro  'frpac) => "Provența-Alpi-Coasta de Azur"
  (mondo-subdiv 'ru  'frpac) => "Прованс — Альпы — Лазурный Берег"
  (mondo-subdiv 'sl  'frpac) => "Provansa-Alpe-Azurna obala"
  (mondo-subdiv 'sr  'frpac) => "Прованса-Алпи-Азурна обала"
  (mondo-subdiv 'th  'frpac) => "แคว้นพรอว็องซาลป์-โกตดาซูร์"
  (mondo-subdiv 'uk  'frpac) => "Прованс-Альпи-Лазурний берег"
  (mondo-subdiv 'ur  'frpac) => "پروانس-آلپ-کوت دازور"
  (mondo-subdiv 'yue 'frpac) => "普羅旺斯-阿爾卑斯-蔚藍海岸"
  (mondo-subdiv 'zh  'frpac) => "普罗旺斯-阿尔卑斯-蓝色海岸"

  ;;;; When not found, either fall back or fail gracefully
  (mondo-subdiv 'en 'ussc 'foo) => "South Carolina"  ; ignore 'foo
  (mondo-subdiv 'en 'usfu)      => ""
  (mondo-subdiv 'fu 'ussc)      => ""
  (mondo-subdiv 'fu 'usfu)      => ""

  ;;;; Language varieties fall back to parents when not found
  (mondo-subdiv 'de_CH 'char) => "Appenzell Ausserrhoden"
  (mondo-subdiv 'de_JP 'char) => "Appenzell Außerrhoden"  ; fall back to 'de
  (mondo-subdiv 'de    'char) => "Appenzell Außerrhoden"
  (mondo-subdiv 'de_CH 'chzh) => "Zürich"  ;| fall back to 'de
  (mondo-subdiv 'de_JP 'chzh) => "Zürich"  ;|
  (mondo-subdiv 'de    'chzh) => "Zürich")


;;;;; Output a hash table

(exemplify-ert mondo-script-ht
  ;;;; Yep, it's a hash table
  (h? (mondo-script-ht 'en)) => t

  ;;;; We can use xht's h-let to bind its values
  (h-let (mondo-script-ht 'fr)
    (format "J'ai trouvé des %s." .Maya.default))
  => "J'ai trouvé des hiéroglyphes mayas."

  (h-let (mondo-script-ht 'en)
    (format "%s is the code for %s (%s)."
            'Cans  .Cans.default  .Cans.short))
  => "Cans is the code for Unified Canadian Aboriginal Syllabics (UCAS).")

(exemplify-ert mondo-langue-ht
  ;;;; Yep, it's a hash table
  (h? (mondo-langue-ht 'en)) => t

  ;;;; We can use xht's h-let to bind its values
  (h-let (mondo-langue-ht 'en)
    (format "They speak fluent %s, %s, and %s."
            .tr.default   .zh.long   .az.short))
  => "They speak fluent Turkish, Mandarin Chinese, and Azeri."

  ;;;; When using only default values, we can also do this
  (h-let (h--hmap key (h-get value "default") (mondo-langue-ht 'fr))
    (format "Elle parle %s, %s et %s." .ja .jv .qug))
  => "Elle parle japonais, javanais et quichua du Haut-Chimborazo.")

(exemplify-ert mondo-territ-ht
  ;;;; Yep, it's a hash table
  (h? (mondo-territ-ht 'en)) => t

  ;;;; We can use xht's h-let to bind its values
  (h-let (mondo-territ-ht 'en)
    (format "She's just been to %s, %s, and %s."
            .BA.short  .CI.variant  .SB.default))
  => "She's just been to Bosnia, Ivory Coast, and Solomon Islands."

  ;;;; When only using default values, we can also do this
  (h-let (h--hmap key (h-get value "default") (mondo-territ-ht 'de))
    (format "%s, %s und %s gehören zum %s." .BA .HR .RS \.039))
  => "Bosnien und Herzegowina, Kroatien und Serbien gehören zum Südeuropa.")

(exemplify-ert mondo-subdiv-ht
  ;;;; Yep, it's a hash table
  (h? (mondo-subdiv-ht 'en)) => t

  ;;;; We can use xht's h-let to bind its values
  (h-let (mondo-subdiv-ht 'en)
    (format "%s consumes a lot of %s sauce."
            .svss.default   .gbwor.default))
  => "San Salvador consumes a lot of Worcestershire sauce."

  ;;;; Subdivisions seem to have only "default" values.
  ;;;; We can then always flatten the hash table to shorten the arguments.
  (h-let (h--hmap key (h-get value "default") (mondo-subdiv-ht 'en))
    (format "%s, %s, %s, and %s\nare the four constituent countries of the %s."
            .gbeng  .gbnir  .gbsct  .gbwls  (mondo-territ 'en 'GB)))
  => "\
England, Northern Ireland, Scotland, and Wales
are the four constituent countries of the United Kingdom."

  ;;;; Naturally, we can filter these hash tables as we wish
  ;;;;; For our example, let's pick a place with very few subdivisions
  (->> (mondo-subdiv-ht 'en)
       (h--hmap (when (string= "sg" (substring key 0 2)) key)
                (h-get value "default")))
  H=> (h* "sg01" "Central Singapore"
          "sg02" "North East"
          "sg03" "North West"
          "sg04" "South East"
          "sg05" "South West")

  ;;;;; Now let's have these keys as symbols and add a second language
  (->> (mondo-subdiv-ht 'en)
       (h--hmap
        (when (string= "sg" (substring key 0 2)) (h-as-symbol key))
        (format "%s — %s" (mondo-subdiv 'zh key) (h-get value "default"))))
  H=> (h* 'sg01 "中区社区发展理事会 — Central Singapore"
          'sg02 "东北社区发展理事会 — North East"
          'sg03 "西北社区发展理事会 — North West"
          'sg04 "东南社区发展理事会 — South East"
          'sg05 "西南社区发展理事会 — South West")

  ;;;;; We could also do the above like this
  (->> (mondo-subdiv-ht 'en)
       (h--sel  (string= "sg" (substring key 0 2)))
       (h--hmap (h-as-symbol key)
                (format "%s — %s"
                        (mondo-subdiv 'zh key)
                        (mondo-subdiv 'en key))))
  H=> (h* 'sg01 "中区社区发展理事会 — Central Singapore"
          'sg02 "东北社区发展理事会 — North East"
          'sg03 "西北社区发展理事会 — North West"
          'sg04 "东南社区发展理事会 — South East"
          'sg05 "西南社区发展理事会 — South West")

  ;;;;; Yet another way — and let's now add a third language
  (->> (mondo-subdiv-ht 'en)
       (h--sel  (string= "sg" (substring key 0 2)))
       (h--hmap (h-as-symbol key)
                (--tree-mapreduce (mondo-subdiv it key)
                                  (concat it " · " acc) '(zh en fr))))
  H=> (h* 'sg01 "中区社区发展理事会 · Central Singapore · Singapour central"
          'sg02 "东北社区发展理事会 · North East · District du Nord-Est"
          'sg03 "西北社区发展理事会 · North West · District du Nord-Ouest"
          'sg04 "东南社区发展理事会 · South East · District du Sud-Est"
          'sg05 "西南社区发展理事会 · South West · District du Sud-Ouest")

  ;;;;; But what if you wanted to output (only) those values, as a string?
  (-as-> (mondo-subdiv-ht 'en) htbl
         (h--sel (string= "sg" (substring key 0 2)) htbl)
         (with-output-to-string
           (h--each htbl
             (princ (--tree-mapreduce (mondo-subdiv it key)
                                      (concat it " · " acc) '(zh en fr)))
             (terpri))))
  => "\
中区社区发展理事会 · Central Singapore · Singapour central
东北社区发展理事会 · North East · District du Nord-Est
西北社区发展理事会 · North West · District du Nord-Ouest
东南社区发展理事会 · South East · District du Sud-Est
西南社区发展理事会 · South West · District du Sud-Ouest
")


;;;;; Internal

(exemplify-ert mondo--lang-parent
  (mondo--lang-parent 'fr_CA)      => "fr"
  (mondo--lang-parent "fr_CA")     => "fr"
  (mondo--lang-parent "fr")        => nil
  (mondo--lang-parent 'fr)         => nil
  (mondo--lang-parent 'az_Cyrl)    => nil
  (mondo--lang-parent 'mn_Mong)    => nil
  (mondo--lang-parent 'en_NL)      => "en_150"    ; Dutch English ⇒ European
  (mondo--lang-parent 'en_150)     => "en_001"    ; European English ⇒ World
  (mondo--lang-parent 'en_ER)      => "en_001"    ; Eritrean English ⇒ World
  (mondo--lang-parent 'en_001)     => "en"        ; World English ⇒ Standard
  (mondo--lang-parent 'en)         => nil
  (mondo--lang-parent 'es_ES)      => "es"        ; European Spanish
  (mondo--lang-parent 'es_PE)      => "es_419"    ; Peruvian Spanish ⇒ LatAm
  (mondo--lang-parent 'es_419)     => "es"        ; Latin American Spanish
  (mondo--lang-parent 'es)         => nil
  (mondo--lang-parent 'pt_AO)      => "pt_PT"     ; Angolan   ⇒ European
  (mondo--lang-parent 'pt_PT)      => "pt"        ; European  ⇒ Standard
  (mondo--lang-parent 'pt_BR)      => "pt"        ; Brazilian ⇒ Standard
  (mondo--lang-parent 'pt)         => nil
  (mondo--lang-parent 'nb)         => "no"        ; Norwegian Bokmål
  (mondo--lang-parent 'nn)         => "no"        ; Norwegian Nynorsk
  (mondo--lang-parent 'sr)         => nil
  (mondo--lang-parent 'sr_Cyrl)    => "sr"        ; Serbian Cyrillic ⇒ Serbian
  (mondo--lang-parent 'bs_Cyrl)    => nil         ; Bosnian Cyrillic ⇒ no parent
  (mondo--lang-parent 'sr_Latn)    => nil         ; Serbian Latin    ⇒ no parent
  (mondo--lang-parent 'bs_Latn)    => "bs"        ; Bosnian Latin    ⇒ Bosnian
  (mondo--lang-parent 'bs)         => nil
  (mondo--lang-parent 'zh_Hant_MO) => "zh_Hant_HK"; Macau       ⇒ Hong Kong
  (mondo--lang-parent 'zh_Hant_HK) => "zh_Hant"   ; Hong Kong   ⇒ Traditional
  (mondo--lang-parent 'zh_Hant)    => nil         ; Traditional ⇒ no parent
  (mondo--lang-parent 'zh_Hans)    => "zh"        ; Simplified  ⇒ Standard
  (mondo--lang-parent 'zh_Hans_SG) => "zh_Hans"   ; Singapore   ⇒ Simplified
  (mondo--lang-parent 'zh)         => nil
  (mondo--lang-parent "")          => nil)

(exemplify-ert mondo--lang-all-parents
  (mondo--lang-all-parents 'zh_Hant_MO) => '("zh_Hant_MO" "zh_Hant_HK" "zh_Hant")
  (mondo--lang-all-parents 'en_NL)      => '("en_NL" "en_150" "en_001" "en")
  (mondo--lang-all-parents 'es_PE)      => '("es_PE" "es_419" "es")
  (mondo--lang-all-parents 'bs_Latn)    => '("bs_Latn" "bs")  ; Bosnian default
  (mondo--lang-all-parents 'sr_Cyrl)    => '("sr_Cyrl" "sr")  ; Serbian default
  (mondo--lang-all-parents 'bs_Cyrl)    => '("bs_Cyrl") ;| Irreducible: falling
  (mondo--lang-all-parents 'sr_Latn)    => '("sr_Latn") ;| back'd change script
  (mondo--lang-all-parents 'fr)         => '("fr")
  (mondo--lang-all-parents "fr")        => '("fr")
  (mondo--lang-all-parents "")          => nil)

(exemplify-ert mondo--title-lang-name
  ;;;; When tag has no name, fall back to name of top named parent
  ;;;; When this is unnamed, fall back to name of primary language tag
  (mondo--title-lang-name 'zh_Hant_MO) => "Traditional Mandarin Chinese"
  (mondo--title-lang-name 'en_AU)      => "Australian English" ;| These three
  (mondo--title-lang-name 'en_US)      => "American English"   ;| are given
  (mondo--title-lang-name 'en_GB)      => "British English"    ;| local names
  (mondo--title-lang-name 'en_GL)      => "English"  ;| These four
  (mondo--title-lang-name 'en_NL)      => "English"  ;| are not,
  (mondo--title-lang-name 'en_150)     => "English"  ;| so we fall back
  (mondo--title-lang-name 'en_001)     => "English"  ;| to just English
  (mondo--title-lang-name 'en)         => "English"
  (mondo--title-lang-name 'es_419)     => "Latin American Spanish"  ; Named
  (mondo--title-lang-name 'es_PE)      => "Spanish"
  (mondo--title-lang-name 'bs_Latn)    => "Bosnian"
  (mondo--title-lang-name 'sr_Cyrl)    => "Serbian"
  (mondo--title-lang-name 'bs_Cyrl)    => "Bosnian" ;| Would be unnamed, so
  (mondo--title-lang-name 'sr_Latn)    => "Serbian" ;| fall back to primary
  (mondo--title-lang-name 'fr_CA)      => "Canadian French"
  (mondo--title-lang-name 'fr_CH)      => "Swiss French"
  (mondo--title-lang-name 'fr_ZA)      => "French"
  (mondo--title-lang-name "fr_ZA")     => "French"
  (mondo--title-lang-name 'fr)         => "French"
  (mondo--title-lang-name "")          => nil)

(exemplify-ert mondo--query->key-1
  (mondo--query->key-1 'Latn)     => 'scripts
  (mondo--query->key-1 "Latn")    => 'scripts
  (mondo--query->key-1 "Hang")    => 'scripts
  (mondo--query->key-1 "de_CH")   => 'languages
  (mondo--query->key-1 "es_409")  => 'languages
  (mondo--query->key-1 "fr")      => 'languages
  (mondo--query->key-1 "FR")      => 'territories
  (mondo--query->key-1 "001")     => 'territories
  (mondo--query->key-1 "US-SC")   => 'subdivisions
  (mondo--query->key-1 "ussc")    => 'subdivisions
  (mondo--query->key-1 "ada")     => 'lan-or-sub
  (mondo--query->key-1 "mga")     => 'lan-or-sub
  (mondo--query->key-1 "Foo")    !!> error)


;;;; Wrapping up

;; Local Variables:
;; coding:                        utf-8
;; mode:                          emacs-lisp
;; indent-tabs-mode:              nil
;; sentence-end-double-space:     nil
;; outline-regexp:                ";;;;* "
;; End:

;;; examples.el ends here
