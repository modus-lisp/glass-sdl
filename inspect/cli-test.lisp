;;;; inspect/cli-test.lisp — the glass-sdl command's argument handling, in the image.
;;;;
;;;; Calls GLASS-SDL.CLI:MAIN the way bin/glass-sdl does, minus the process: no window
;;;; opens, because every case here returns before VIEW.

(defpackage #:glass-sdl.cli-test (:use #:cl) (:export #:run))
(in-package #:glass-sdl.cli-test)

(defun call (&rest args)
  "MAIN on ARGS => (values exit-code stdout stderr)."
  (let* ((err (make-string-output-stream))
         (code nil)
         (out (with-output-to-string (*standard-output*)
                (let ((*error-output* err)) (setf code (glass-sdl.cli:main args))))))
    (values code out (get-output-stream-string err))))

(defun run ()
  (let ((fails 0))
    (flet ((check (name ok) (format t "  ~:[FAIL~;ok  ~]  ~a~%" ok name) (unless ok (incf fails))))
      (format t "~&=== glass-sdl command ===~%")
      (dolist (flag '("--help" "-h"))
        (multiple-value-bind (code out) (call flag)
          (check (format nil "~a: usage on stdout, exit 0" flag)
                 (and (eql code 0) (search "usage: glass-sdl" out)))))
      (multiple-value-bind (code out err) (call "localhost" "notaport")
        (check "a bad port: usage on stderr, exit 2"
               (and (eql code 2) (string= out "") (search "usage: glass-sdl" err))))
      (multiple-value-bind (code) (call "--bogus")
        (check "an unknown option: exit 2" (eql code 2)))
      (multiple-value-bind (code) (call "a" "1" "b")
        (check "three arguments: exit 2" (eql code 2))))
    (when (plusp fails) (error "glass-sdl command: ~d failures" fails))
    t))
