;;; early-init.el  -*- lexical-binding: t; -*-

;; https://www.reddit.com/r/emacs/comments/1bfk7mj
(setq default-frame-alist
      '(
        ;; Setting the face in here prevents flashes of
        ;; color as the theme gets activated
        (background-color . "#000000")
        (ns-appearance . dark)
        (ns-transparent-titlebar . t)))
