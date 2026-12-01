;;;; src/cli.lisp — the `glass-sdl' command: a glass desktop in a native window.
;;;;
;;;; MAIN takes the argument list and RETURNS an exit code; it never quits.  bin/glass-sdl
;;;; quits with what it returns, and the tests call it in the image:
;;;; (glass-sdl.cli:main '("--help")).  VIEW runs on the calling thread until the window
;;;; closes, which is what macOS needs: bin/glass-sdl calls it from the main thread.

(defpackage #:glass-sdl.cli
  (:use #:cl)
  (:export #:main #:usage))

(in-package #:glass-sdl.cli)

(defun usage (stream)
  (format stream "usage: glass-sdl [host] [port]

Open a native window onto a glass desktop over RFB, with its keyboard, mouse and
sound, until the window closes.  HOST defaults to 127.0.0.1 and PORT to 5901;
HOST may also be unix:/path/seat-1.rfb for a socket file.  Needs libSDL2.

options:
  -h, --help        this text

environment:
  SDL_VIDEODRIVER   SDL's video driver, as SDL reads it (dummy: no window)
  LISP              the Lisp bin/glass-sdl runs on (default: sbcl)
"))

(defun bad (stream fmt &rest args)
  (format stream "glass-sdl: ~?~%~%" fmt args)
  (usage stream)
  2)

(defun main (args)
  (cond ((intersection args '("-h" "--help") :test #'string=)
         (usage *standard-output*) 0)
        ((> (length args) 2)
         (bad *error-output* "expected at most a host and a port, got ~{~s~^ ~}" args))
        ((and (first args) (string= "-" (first args) :end2 (min 1 (length (first args)))))
         (bad *error-output* "unknown option ~s" (first args)))
        (t
         (let* ((host (or (first args) "127.0.0.1"))
                (port (if (second args)
                          (ignore-errors (parse-integer (second args)))
                          5901)))
           (if (not (and port (< 0 port 65536)))
               (bad *error-output* "not a port: ~s" (second args))
               (handler-case (progn (glass-sdl:view :host host :port port) 0)
                 (error (e)
                   (let ((m (princ-to-string e)))  ; VIEW's errors already say whose they are
                     (format *error-output* "~&~:[glass-sdl: ~;~]~a~%" (search "glass-sdl:" m) m))
                   1)))))))
