;;;; inspect/probes.lisp — bindings-probe.lisp, run from bin/test in a fresh image.
;;;;
;;;; The probe is a standalone script (CI's platform matrix runs it alone, and it ends
;;;; in SB-EXT:QUIT with its verdict), and it initialises SDL and quits it, which is
;;;; better done in a process of its own.  So it runs as written, on $LISP, under SDL's
;;;; dummy video driver -- no display -- and the suite fails if it exits non-zero.  It
;;;; needs libSDL2 installed, as glass-sdl does.
;;;;
;;;; audio-probe.lisp asks for an audio device, so it stays a program you run by hand.

(defpackage #:glass-sdl.probes (:use #:cl) (:export #:run))
(in-package #:glass-sdl.probes)

(defun run ()
  (let ((lisp (or (uiop:getenv "LISP") "sbcl"))
        (probe (asdf:system-relative-pathname "glass-sdl" "inspect/bindings-probe.lisp")))
    (format t "~&=== bindings probe (SDL_VIDEODRIVER=dummy) ===~%")
    (finish-output)
    ;; Only when unset: CI sets it, and setting it needs sb-posix, which Windows lacks.
    (unless (uiop:getenv "SDL_VIDEODRIVER") (setf (uiop:getenv "SDL_VIDEODRIVER") "dummy"))
    (let ((code (nth-value 2 (uiop:run-program (list lisp "--script" (namestring probe))
                                               :output :interactive :error-output :interactive
                                               :ignore-error-status t))))
      (unless (eql code 0) (error "bindings-probe.lisp exited ~a" code)))
    t))
