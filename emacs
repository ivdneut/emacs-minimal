(require 'package)
(package-initialize)

(require 'org-tempo)

;;
;; Set custom key bindings.
;;
(global-set-key [home] 'back-to-indentation)
(global-set-key (kbd "C-z") 'undo) ;; set ctrl-z to undo, since the normal ctrl-z is useless
(global-set-key (kbd "C-S-z") 'redo) ;; set ctrl-shift-Z to redo
(global-set-key (kbd "C-f") 'isearch-forward) ;; Like most applications
(define-key isearch-mode-map [(control f)] 'isearch-repeat-forward) ;; Move all isearch features to ctrl-f
(global-set-key (kbd "C-s") 'save-buffer) ;; Like most applications
(global-set-key (kbd "C-v") 'yank) ;; It's annoying to accidentally paste with C-v and scroll down instead.
(global-set-key (kbd "C-|") 'split-window-right)
(global-set-key (kbd "C-=") 'split-window-below)
;; keypad 5 goes to beginning of file by default if numlock is off. Make it do nothing instead.
;; need both kp-5 and kp-begin setting because if emacs is running in terminal it inserts 5 in the text.
(global-set-key (kbd "<kp-5>") 'ignore)
(global-set-key (kbd "<kp-begin>") 'ignore)
(global-set-key (kbd "C-c Q") 'save-buffers-kill-emacs) ;; Quit the emacs daemon also
(global-set-key (kbd "<escape>") 'keyboard-escape-quit)

;;
;; Unset some key bindings that just get in the way
;;
(global-unset-key (kbd "M-="))  ;; Toggles window between full screen and tiled to half in chromeos
(global-unset-key (kbd "M-]"))  ;; Moves window to right half of screen in chromeos
(global-unset-key (kbd "M-["))  ;; Moves window to left half of the screen in chromeos
(global-unset-key (kbd "C-b"))  ;; Interferes with tmux prefix key
;; C-/ comments lines in VSCode. Can't be rebound in Emacs, so just disable.
(global-unset-key (kbd "C-/"))

(defun my-inhibit-startup-screen-always ()
  "Startup screen inhibitor for `command-line-functions`.
Inhibits startup screen on the first unrecognised option."
  (ignore (setq inhibit-startup-screen t)))
(add-hook 'command-line-functions #'my-inhibit-startup-screen-always)

(delete-selection-mode 1) ;; Allow pasting to overwrite current selection
(setq scroll-conservatively 101) ;; Smooth scrolling
(setq scroll-step 1)
(setq scroll-margin 3)
(global-hl-line-mode 1)
(set-face-background hl-line-face "color-234")
(electric-pair-mode 1)
(setq auto-revert-mode t)

;; Install treesitter language grammars.
(setq treesit-extra-load-path '("~/.emacs.d/tree-sitter" "~/.config/emacs/tree-sitter"))
(setq treesit-load-name-override-list
      '((go "libtree-sitter-go" "tree_sitter_go"))) 
(setq treesit-font-lock-level 4)

;; Repositories for tree-sitter grammars:
;; https://github.com/emacs-tree-sitter/tree-sitter-langs/tree/master/repos
;;
;; Set repo URLs for languages that are not auto detected
(setq treesit-language-source-alist
      '((typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
        (tsx "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")))

(define-derived-mode asm-ts-mode asm-mode "Asm[TS]"
  "Major mode for editing Assembly code using tree-sitter."
  (when (treesit-ready-p 'asm)
    (treesit-parser-create 'asm)
    ;; Initialize tree-sitter settings
    (treesit-major-mode-setup)))

(add-to-list 'auto-mode-alist '("\\.s\\'" . asm-ts-mode))
(add-to-list 'auto-mode-alist '("\\.S\\'" . asm-ts-mode))
(add-to-list 'auto-mode-alist '("\\.asm\\'" . asm-ts-mode))

(add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))
(add-to-list 'auto-mode-alist '("\\.c\\'" . c-ts-mode))
(add-to-list 'auto-mode-alist '("\\.cpp\\'" . c++-ts-mode))
(add-to-list 'auto-mode-alist '("\\.py\\'" . python-ts-mode))
(add-to-list 'auto-mode-alist '("\\.java\\'" . java-ts-mode))
(add-to-list 'auto-mode-alist '("\\.go\\'" . go-ts-mode))
(add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-ts-mode))
(add-to-list 'auto-mode-alist '("\\.sh\\'" . bash-ts-mode))
(add-to-list 'auto-mode-alist '("\\.bash\\'" . bash-ts-mode))
(add-to-list 'auto-mode-alist '("bashrc" . bash-ts-mode))
(add-to-list 'auto-mode-alist '("bash_profile'" . bash-ts-mode))
;; (add-to-list 'auto-mode-alist '("\\.env\\'" . bash-ts-mode))
(add-to-list 'auto-mode-alist '("\\.toml\\'" . toml-ts-mode))
(add-to-list 'auto-mode-alist '("\\.json\\'" . json-ts-mode))
(add-to-list 'auto-mode-alist '("\\.html\\'" . html-ts-mode))
(add-to-list 'auto-mode-alist '("\\.htm\\'" . html-ts-mode))
(add-to-list 'auto-mode-alist '("\\.css\\'" . css-ts-mode))

;; Note: Emacs does not have a built-in 'perl-ts-mode' yet, 
;; so perl files will still rely on standard perl-mode.

(use-package corfu
    :ensure t
    ;; Optional: Enable Corfu globally for all buffers
    :init
    (global-corfu-mode)
    :custom
    (corfu-auto t)                 ;; Enable auto-completion popups
    (corfu-auto-delay 0.1)         ;; Optional: speed up popup rendering
    (corfu-auto-prefix 2)         ;; Optional: trigger after typing 2 characters
    :config
    (keymap-set corfu-map "RET" `(menu-item "" nil :filter
					    ,(lambda (&optional _)
					       (and (derived-mode-p 'eshell-mode 'comint-mode)
						    #'corfu-send)))))

(defun new-frame-setup (frame)
  (when (display-graphic-p frame)
    (message "window system")
    (tool-bar-mode -1)
    (load-theme 'modus-operandi t)
    (modify-frame-parameters frame
			     '((vertical-scroll-bars . right)))))

;; Enable the terminal dropdown fallback on Emacs < 31
(use-package corfu-terminal
    :if (not (display-graphic-p))
    :ensure t
    :bind (:map corfu-map
		("<escape>" . corfu-quit))
    :custom
    (corfu-quit-no-match t)
    :config
    (corfu-terminal-mode +1)
    )

;; Run for already-existing frames
(mapc 'new-frame-setup(frame-list))
;; Run when a new frame is created
(add-hook 'after-make-frame-functions 'new-frame-setup)

;;
;; Set backup directory where backup files are supposed to endup.
;;
(setq
   backup-by-copying t      ; don't clobber symlinks
   backup-directory-alist
    '(("." . "~/tmp/emacs-saves/"))    ; don't litter my fs tree
   delete-old-versions t
   kept-new-versions 6
   kept-old-versions 2
   version-control t)       ; use versioned backups

;; (setq undo-tree-auto-save-history nil)
(setq undo-tree-history-directory-alist '(("." . "~/tmp/.emacs-saves/undo-tree-history")))

;;
;; Use shell-script-mode for .env files
;; Use lisp mode for the emacs config file
;;
(setq auto-mode-alist
	     (append auto-mode-alist
		      '(("\\.env\\'" . shell-script-mode)
		       ("emacs\\'" . lisp-mode))
		       ))

(use-package racket-mode
    :mode (("\.rkt\'" . racket-hash-lang-mode))
    :config (define-key racket-mode-map (kbd "<f7>") 'racket-run-with-debugging))

(require 'asm-mode)
(add-hook 'asm-mode-hook (lambda ()
                           ;; (setq indent-tabs-mode nil) ; use spaces to indent
                           (electric-indent-mode -1) ; indentation in asm-mode is annoying
                           (setq tab-stop-list (number-sequence 4 12 40 ))))
;; Show colors in compilation output
(add-hook 'compilation-filter-hook 'ansi-color-compilation-filter)

(use-package eglot
  :hook ((python-mode . eglot-ensure)
         (c-ts-mode . eglot-ensure)
         (c++-ts-mode . eglot-ensure)
         (python-ts-mode . eglot-ensure)
         (typescript-ts-mode . eglot-ensure)
	 (java-ts-mode . eglot-ensure))
  :bind (:map eglot-mode-map
	      ("<f2>" . eglot-rename)
	      ("<f12>" . xref-find-definitions)))

;; 1. AsciiDoc editing
(use-package adoc-mode
  :ensure t
  :mode ("\\.adoc\\'" "\\.asciidoc\\'"))

;; 2. Edit & preview the external .dot file directly in Emacs
(use-package graphviz-dot-mode
  :ensure t
  :mode "\\.dot\\'"
  :config
  (setq graphviz-dot-indent-width 4
        graphviz-dot-preview-extension "svg")) ; Renders crisp SVGs in Emacs

;;
;; Enable ido mode
;;
(setq ido-enable-flex-matching t)
(setq ido-everywhere t)
(ido-mode 1)
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
