;; Copyright (C) 2024
;;
;; Author:  <9th-gluon>
;; Maintainer:  <9th-gluon>
;; Created: December 09, 2024
;; Modified: December 09, 2024
;; Version: 0.0.1
;; Keywords:
;; Homepage: https://github.com/9th-gluon/ow
;; Package-Requires: ((macs "24.3"))
;;
;; This file is not part of GNU Emacs.
;;
;;Description: Wayland scanner that generates Odin bindings.

(provide 'wayland-scanner)
(require 'xml)

;;"XML files for which Odin files are to be generated"
(setq xml-files
      '("protocols/wayland.xml"
        "protocols/xdg-shell.xml"
        "protocols/viewporter.xml"
        "protocols/cursor-shape-v1.xml"
        "protocols/xdg-toplevel-icon-v1.xml"
        "protocols/tablet-v2.xml"
        "protocols/presentation-time.xml"
        "protocols/linux-dmabuf-v1.xml"
        ))

(wayland-scanner)

;;;###autoload
(defun wayland-scanner()
  "generates client and server Odin bindings from *xml-files*"
  (let ((protocols (mapcar #'wayland-scanner-parse-xml xml-files))
        ;; (type '('bindings 'implementation))
        )
    (wayland-scanner-generate-client-bindings-misc protocols)
    (wayland-scanner-generate-server-misc)
    (dolist (protocol protocols)
      (wayland-scanner-generate-client-bindings protocol protocols)
      ;; (wayland-scanner-server-bindings protocol)
      )
    ))

(defun wayland-scanner-generate-client-bindings (protocol &optional protocols)
  "put all client generated code in [client] directory"
  (let ((protocol-name (wl-protocol-name protocol))
        (protocol-file-name (concat "bindings/client/"
                                    (wl-protocol-name protocol) "_protocol.odin"))
        (file-name (concat "bindings/client/" (wl-protocol-name protocol)  ".odin"))
        (interfaces (wl-protocol-interfaces protocol)))
    (write-region "" nil file-name)
    (write-region "" nil protocol-file-name)
    ;; create protocol files
    (with-temp-file protocol-file-name
      ;; (insert-file-contents file-name)
      ;; (goto-char (point-max))
      (insert "#+build linux\n")
      (insert "package wayland_odin")
      (newline 2)
      (insert "// Found "
              (number-to-string (length interfaces))
              " interfaces\n")
      ;; print all interface types
      (cl-loop for interface in interfaces do
               (if (wl-interface-summary interface)
                   (insert "/* " (wl-interface-summary interface) " */\n"))
               (insert (wl-interface-name interface) " :: struct {}\n" )
               (newline))
      ;; prints interface request procs and event listeners for client
      (dolist (interface interfaces)
        (wayland-scanner-print-odin-procs
         (wl-interface-requests interface) (wl-interface-name interface) protocol-name)
        (wayland-scanner-print-struct
         (wl-interface-events interface)
         (wl-interface-name interface) 'client)
        (wayland-scanner-print-enum interface protocol-name)
        ;; print wl_display procs to be loadad at runtime
        (when (string= (wl-interface-name interface) "wl_display")
          (insert "\n/* NOTE: All the procs in this struct need to be loaded manually at runtime by the user */")
          (insert "\ndisplay_core :: struct {\n")
          (dolist (proc (wayland-scanner-client-display-procs-list))
            (insert "\t/* " (odin-proc-description proc) " */\n")
            (insert "\t" (odin-proc-name proc) " : proc \"c\" (")
            (dolist (a (odin-proc-args proc))
              (if (eql (length (odin-proc-args proc)) 1)
                  (let ((arg (car (odin-proc-args proc))))
                    (insert (proc-arg-name arg) " : " (proc-arg-type arg)))
                (progn
                  (insert (proc-arg-name a) " : " (proc-arg-type a) ", "))))
            (insert ") ")
            (if (odin-proc-return-value proc)
                (insert "-> " (odin-proc-return-value proc)))
            (insert " \"wl_display_" (odin-proc-name proc)  "\",\n\n")
            )
          ;;(wayland-scanner-print-display-procs)
          (insert "}\n\n"))
        ))
    ;; create the other file that encapsulates the procs in protocol file
    (with-temp-file file-name
      (insert "#+build linux\npackage wayland_odin\n")
      (newline)
      ;; print protocol struct
      (insert protocol-name "_protocol :: struct {\n")
      (dolist (interface interfaces)
        (let ((name (wayland-scanner-remove-interface-prefix
                     (wl-interface-name interface))))
          (insert "\t" name " : "
                  (capitalize (wl-interface-name interface)) ",\n")))
      (if (not (string= protocol-name "wayland"))
          (insert "\n\t/* [private] types */\n"
                  "\t_types : ["
                  (number-to-string
                   (+ (wayland-scanner-get-max-null-length protocol)
                      (wayland-scanner-get-arg-length protocol)))
                  "]"
                  ;; (if (string= protocol-name "wayland") "^" "")
                  "^Interface,\n"))
      (insert "}\n")
      (insert "\ninit_" protocol-name " :: proc ( " protocol-name " : ^"
              protocol-name "_protocol ) {\n")
      ;; print protocol private code in init
      (if (not (string= protocol-name "wayland"))
          (let ((null-length (wayland-scanner-get-max-null-length protocol))
                (types (wayland-scanner-get-arg-types protocol)))
            (insert "\tClient." protocol-name " = " protocol-name "\n")
            (newline)
            (dotimes (num null-length)
              (insert "\t" protocol-name "._types[" (number-to-string num) "] = nil\n"))
            ;; print types list
            (let ((len null-length))
              (dolist (type types)
                (dolist (arg (wl-interface-type-args type))
                  (cl-loop for a in arg for index from 0 do
                           (insert "\t" protocol-name "._types["
                                   (int-to-string len) "] = ")
                           (if (wl-arg-interface a)
                               (if (string= (wayland-scanner-get-interface-prefix
                                             (wl-arg-interface a))
                                            "wl")
                                   (insert "&Client.wayland." (wayland-scanner-remove-interface-prefix
                                                               (wl-arg-interface a))
                                           ".interface^\n")
                                 (insert "&Client." (wayland-scanner-get-protocol-name protocols (wl-arg-interface a))
                                         "." (wayland-scanner-remove-interface-prefix (wl-arg-interface a)) ".interface\n"))
                             (insert "nil\n"))
                           (setq len (1+ len))
                           ))))
            (let ((len null-length))
              (dolist (interface interfaces)
                (let ((iname (wayland-scanner-remove-interface-prefix (wl-interface-name interface)))
                      (arg-interface nil)
                      (ret-index 0))
                  (newline)
                  (cl-loop for request in (wl-interface-requests interface) for index from 0 do
                           (insert "\t" protocol-name "." iname ".request_messages["
                                   (int-to-string index) "] = " )
                           (insert "{ \"" (wl-message-name request) "\", ")
                           (setq ret-index 0)
                           (if (wl-message-args request)
                               (progn
                                 (insert "\"")
                                 (insert (print-arg-sig (wl-message-args request)
                                                        (wl-message-since request)))
                                 (dolist (type types)
                                   (if (and (string= (wl-interface-type-interface-name type)
                                                     (wl-interface-name interface))
                                            (string= (wl-interface-type-message-name type)
                                                     (wl-message-name request)))
                                       (dolist (arg (wl-interface-type-args type))
                                         (setq ret-index len)
                                         (setq len (+ len (length arg))))
                                     ))
                                 (insert "\""))
                             (insert "\"\""))
                           (insert ", &" protocol-name "._types[" (int-to-string ret-index) "] }\n")
                           )
                  (newline)
                  (cl-loop for event in (wl-interface-events interface) for index from 0 do
                           (insert "\t" protocol-name "." iname ".event_messages["
                                   (int-to-string index) "] = " )
                           (insert "{ \"" (wl-message-name event) "\", ")
                           (setq ret-index 0)
                           (if (wl-message-args event)
                               (progn
                                 (insert "\"")
                                 (insert (print-arg-sig (wl-message-args event)
                                                        (wl-message-since event)))
                                 (dolist (type types)
                                   (if (and (string= (wl-interface-type-interface-name type)
                                                     (wl-interface-name interface))
                                            (string= (wl-interface-type-message-name type)
                                                     (wl-message-name event)))
                                       (dolist (arg (wl-interface-type-args type))
                                         (setq ret-index len)
                                         (setq len (+ len (length arg))))
                                     ))
                                 (insert "\""))
                             (insert "\"\""))
                           (insert ", &" protocol-name "._types[" (int-to-string ret-index) "] }\n")
                           )
                  (newline)
                  ;; print interface definition
                  (insert "\t" protocol-name "." iname ".interface = {\n" "\t\t\""
                          (wl-interface-name interface) "\", " (wl-interface-version interface) ",\n")
                  (if (wl-interface-requests interface)
                      (insert "\t\t" (int-to-string (length (wl-interface-requests interface))) ", &"
                              protocol-name "." iname ".request_messages[0],\n")
                    (insert "\t\t0, nil,\n"))
                  (if (wl-interface-events interface)
                      (insert "\t\t" (int-to-string (length (wl-interface-events interface))) ", &"
                              protocol-name "." iname ".event_messages[0],\n")
                    (insert "\t\t0, nil\n"))
                  (insert "\t}\n")
                  )
                ))
            (dolist (interface interfaces)
              (insert "\t" protocol-name "." (wayland-scanner-remove-interface-prefix
                                              (wl-interface-name interface)) "._methods = &Populate_"
                                              (capitalize (wl-interface-name interface)) "_Methods\n")
              ))
        (insert "\tClient.wayland = wayland
\twayland_any := any {rawptr(Client.wayland),
                        typeid_of(type_of(Client.wayland^))}
\tload_symbols(&wayland_any)
")
        (newline)
        (dolist (interface interfaces)
          (insert "\twayland." (wayland-scanner-remove-interface-prefix
                                (wl-interface-name interface))
                  "._methods = &Populate_" (capitalize (wl-interface-name interface))
                  "_Methods\n")))
      (insert "}\n")
      ;; print interface structs with proc defs
      (dolist (interface interfaces)
        (let ((name (wayland-scanner-remove-interface-prefix
                     (wl-interface-name interface)))
              (iname (wl-interface-name interface))
              (cname (capitalize (wl-interface-name interface))))
          (newline)
          (insert cname " :: struct {\n")
          (insert "\tinterface : ")
          (if (string= protocol-name "wayland")
              (insert "^Interface \"" iname "_interface\",\n")
            (insert "Interface,\n"))
          (if (string= iname "wl_display") (insert "\t_private : display_core,\n"))
          (insert "\ttype : ^" iname ",\n\n")
          (when (not (string= protocol-name "wayland"))
            (if (or (wl-interface-requests interface)
                    (wl-interface-events interface))
                (insert "\t/* Private */\n"))
            (if (wl-interface-requests interface)
                (insert "\trequest_messages : ["
                        (number-to-string (length (wl-interface-requests interface)))
                        "]Message,\n"))
            (if (wl-interface-events interface)
                (insert "\tevent_messages : ["
                        (number-to-string (length (wl-interface-events interface)))
                        "]Message,\n")))
          ;; (if (string= protocol-name "wayland")
          ;;    (insert "\ttype : ^" iname ",\n"))
          ;; add display interface procs to be read at runtime in the object
          (insert "\tusing _methods : ^" cname "_Methods,\n")
          (insert "}\n")
          (newline)
          (insert cname "_Methods :: struct {")
          ;; print getters and setters
          (newline)
          (insert "\tusing _ : GetSetters(" cname  "),\n")
          (when (string= iname "wl_display")
            (dolist (proc (wayland-scanner-client-display-procs-list))
              (insert "\t/* " (odin-proc-description proc) " */\n")
              (insert "\t" (odin-proc-name proc) " : proc \"contextless\" (")
              (dolist (a (odin-proc-args proc))
                (if (and (eql (length (odin-proc-args proc)) 1)
                         (not (string= (proc-arg-name a) "display")))
                    (let ((arg (car (odin-proc-args proc))))
                      (insert "self : ^Wl_Display, " (proc-arg-name arg) " : "
                              (proc-arg-type arg) ))
                  (if (string= (proc-arg-name a) "display")
                      (insert "self : ^Wl_Display")
                    (progn
                      (insert ", " (proc-arg-name a))
                      (insert " : " (proc-arg-type a))))))
              (insert ") ")
              (if (odin-proc-return-value proc)
                  (insert "-> " (odin-proc-return-value proc)))
              (insert ",\n\n")
              ))
          (wayland-scanner-print-odin-destroy-proc (wl-interface-requests interface)
                                                   cname t)
          ;; print interface request proc signatures
          (cl-loop for count from 0 for request in (wl-interface-requests interface) do
                   (wayland-scanner-print-odin-proc request count cname protocol-name t nil))
          (if (wl-interface-events interface)
              (insert "\n\tadd_listener : proc \"contextless\" ( self : ^" cname ", listener : ^"
                      iname "_listener, data : rawptr ) -> i32,\n"))
          (insert "}\n")
          (insert "\nPopulate_" cname "_Methods := " cname "_Methods {\n")
          (newline)
          (if (string= iname "wl_display")
              (dolist (proc (wayland-scanner-client-display-procs-list))
                (insert "\t" (odin-proc-name proc) " = #force_inline proc \"contextless\" (")
                (dolist (a (odin-proc-args proc))
                  (if (and (eql (length (odin-proc-args proc)) 1)
                           (not (string= (proc-arg-name a) "display")))
                      (let ((arg (car (odin-proc-args proc))))
                        (insert "self : ^Wl_Display, " (proc-arg-name arg) " : "
                                (proc-arg-type arg) ))
                    (if (string= (proc-arg-name a) "display")
                        (insert "self : ^Wl_Display")
                      (progn
                        (insert ", " (proc-arg-name a))
                        (insert " : " (proc-arg-type a))))))
                (insert ")")
                (if (odin-proc-return-value proc)
                    (insert "-> " (odin-proc-return-value proc)))
                (insert " {\n")
                (if (and (odin-proc-return-value proc)
                         (string= (substring (odin-proc-return-value proc) 0 1) "^")
                         (not (string= (odin-proc-return-value proc) "^EventQueue")))
                    (insert "\t\tself.type = ")
                  (if (odin-proc-return-value proc)
                      (insert "\t\treturn ")
                    (insert "\t\t")))
                (insert "self._private." (odin-proc-name proc) "( ")
                (dolist (a (odin-proc-args proc))
                  (if (and (eql (length (odin-proc-args proc)) 1)
                           (not (string= (proc-arg-name a) "display")))
                      (let ((arg (car (odin-proc-args proc))))
                        (insert (proc-arg-name arg) " "))
                    (if (eql (length (odin-proc-args proc)) 1)
                        (insert "self.type ")
                      (if (string= (proc-arg-name a) "display")
                          (insert "self.type ")
                        (insert ", " (proc-arg-name a)  ))))
                  )
                (insert ")")
                (if (or (string= (odin-proc-name proc) "connect")
                        (string= (odin-proc-name proc) "connect_to_fd"))
                    (insert "\n\t\treturn self.type"))
                (newline)
                (insert "\t},\n")
                )
            )
          (wayland-scanner-print-odin-procs (wl-interface-requests interface) cname
                                            protocol-name t t (string= protocol-name "wayland"))
          (if (wl-interface-events interface)
              (insert "\n\tadd_listener = #force_inline proc \"contextless\" ( self : ^" cname
                      ", \n\t\t\tlistener : ^" iname "_listener, data : rawptr ) -> i32 {\n"
                      "\t\treturn Client.proxy.add_listener( cast(^Proxy)"
                      "self.type , \n\t\t\tcast(^[^]Implementation)listener, data )\n"
                      "\t}\n"))
          (insert "}\n")
          )))
    ))

(defun wayland-scanner-get-protocol-name (protocols interface-name)
  (let ((protocol-name nil))
    (dolist (protocol protocols)
      (dolist (interface (wl-protocol-interfaces protocol))
        (if (string= (wl-interface-name interface) interface-name)
            (setf protocol-name (wl-protocol-name protocol)))))
    protocol-name))

(defun wayland-scanner-print-enum (interface protocol-name)
  (if (wl-interface-enums interface)
      (dolist (enum (wl-interface-enums interface))
        (if (wl-enum-description enum)
            (insert "\n/* " (wl-enum-description enum) "*/\n"))
        (insert (upcase protocol-name) "_"
                (upcase (wayland-scanner-remove-interface-prefix
                         (wl-interface-name interface)))
                "_" (upcase (wl-enum-name enum)) " :: enum i32 {\n")
        (dolist (entry (wl-enum-entries enum))
          (if (wl-entry-summary entry)
              (insert "\t/* " (wl-entry-summary entry) " */\n"))
          (insert "\t"
                  (if (numberp (read (wl-entry-name entry)))
                      "_" "")
                  (upcase (wl-entry-name entry)) "\t= "
                  (wl-entry-value entry) ",\n")
          )
        (insert "}\n")
        ))
  )

(defun print-arg-sig (args since)
  "returns an argument signaure string. Called while defining request and event struct of a protocol"
  (let ((signature nil))
    (if since
        (setf signature (concat signature (insert since))))
    (cl-loop for arg in args do
             (if (wl-arg-allow-null arg)
                 (setf signature (concat signature "?")))
             (setf signature (concat signature
                                     (cond
                                      ((string= (wl-arg-type arg) "object") "o")
                                      ((string= (wl-arg-type arg) "uint") "u")
                                      ((string= (wl-arg-type arg) "int") "i")
                                      ((string= (wl-arg-type arg) "fixed") "f")
                                      ((string= (wl-arg-type arg) "string") "s")
                                      ((string= (wl-arg-type arg) "array") "a")
                                      ((string= (wl-arg-type arg) "fd") "h")
                                      ((string= (wl-arg-type arg) "new_id")
                                       (if (wl-arg-interface arg) "n" "su"))
                                      ))
                   ))
    (if (null signature) "" signature)
    ))

(defun wayland-scanner-get-arg-types (protocol)
  (let ((types nil)
        (len 0))
    (cl-loop for interface in (wl-protocol-interfaces protocol) do
             (setq types (append types (wayland-scanner-get-message-types
                                        (wl-interface-requests interface)
                                        (wl-interface-name interface))))
             (setq types (append types (wayland-scanner-get-message-types
                                        (wl-interface-events interface)
                                        (wl-interface-name interface))))
             )
    types))

(defun wayland-scanner-get-arg-length (protocol)
  (let ((types (wayland-scanner-get-arg-types protocol))
        (len 0))
    (cl-loop for type in types do
             (cl-loop for arg in (wl-interface-type-args type) do
                      (setq len (+ len (length arg))))
             )
    len))

(defun wayland-scanner-get-message-types (messages interface-name)
  (let ((types (make-wl-interface-type))
        (interface-types (list ))
        (len 0) (index 0))
    (cl-loop for msg in messages do
             (cl-loop for arg in (wl-message-args msg) do
                      (if (wl-arg-interface arg)
                          (progn (setf (wl-interface-type-args types)
                                       (append (wl-interface-type-args types)
                                               (list (wl-message-args msg))))
                                 (setf (wl-interface-type-index types) len)
                                 (setf (wl-interface-type-interface-name types) interface-name)
                                 (setf (wl-interface-type-message-name types) (wl-message-name msg))
                                 (setf index len)
                                 (setq len (+ len (length (wl-message-args msg))))
                                 (setf interface-types
                                       (append interface-types
                                               (list types)))
                                 (setf types (make-wl-interface-type))
                                 (cl-return))
                        (cl-return))
                      ))
    interface-types))

(defun wayland-scanner-get-max-null-length (protocol)
  (let ((lisr nil) (lise nil))
    (when (wl-protocol-interfaces protocol)
      (cl-loop for interface in (wl-protocol-interfaces protocol) do
               (if (wl-interface-requests interface)
                   (cl-loop for req in (wl-interface-requests interface) do
                            (setq lisr (append lisr (list (length (wl-message-args req)))))))
               (if (wl-interface-events interface)
                   (cl-loop for eve in (wl-interface-events interface) do
                            (setq lise (append lise (list (length (wl-message-args eve)))))))
               )
      (if (> (length lisr) (length lise))
          (apply #'max lisr)
        (apply #'max lise))
      )))

(defun wayland-scanner-get-protocol-prefix (protocol)
  (let ((name nil))
    (setq name (wl-interface-name (car (wl-protocol-interfaces protocol))))
    (car (split-string name "_"))))

(defun wayland-scanner-get-interface-prefix (interface-name)
  (car (split-string interface-name "_")))

(defun wayland-scanner-remove-interface-prefix (name)
  "removes the prefix of the protocol in the provided name string"
  (combine-and-quote-strings (cdr (split-string name "_")) "_"))

(defun wayland-scanner-print-odin-destroy-proc (messages interface-name &optional only-sig encapsulated)
  ;; print destory proc, if present
  ;; skip for wl_display, wl_display_destroy is loaded at runtime
  ;; from libwayland-client.so
  (let ((is-destroy nil) (is-destructor nil))
    (dolist (msg messages)
      (if (string= (wl-message-type msg) "destructor")
          (setq is-destructor t))
      (if (string= (wl-message-name msg) "destroy")
          (setq is-destroy t)))
    (if (and is-destroy (not is-destructor))
        (insert "\n/* WARN : interface " interface-name " has destroy but no destructor */\n"))
    (if (and (not is-destroy)
             (not (string= interface-name "Wl_Display"))
             (not (string= interface-name "wl_display")))
        (insert (if (or only-sig encapsulated)
                    "\t" (concat interface-name "_"))
                "destroy"
                (if (and only-sig (not encapsulated))
                    " : "
                  (if encapsulated " = " " :: "))
                "proc "
                (if (or only-sig encapsulated) "\"contextless\"" "\"c\"")
                " ( "
                (if (or only-sig encapsulated)
                    (if encapsulated
                        (concat "self : ^" interface-name ") {\n"
                                "\t\tClient.proxy.destroy(cast(^Proxy)"
                                "self.type)\n\t},\n")
                      (concat "self : ^" interface-name "),\n")) "")
                (if (and (not encapsulated) (not only-sig))
                    (concat interface-name " : ^" interface-name ") {\n"
                            "\t\tClient.proxy.destroy(cast(^Proxy) "
                            interface-name " )\n}\n") "")
                ))))

(defun wayland-scanner-print-odin-procs (messages interface-name protocol-name
                                                  &optional only-sig encapsulated is-wayland)
  ;; set user data
  (if encapsulated
      (insert "\tset_user_data = #force_inline proc \"contextless\" ( self ")
    (insert interface-name "_set_user_data :: proc \"contextless\" ( " interface-name))
  (insert " : ^" interface-name ", user_data : rawptr ) {\n")
  (if encapsulated
      (insert "\t\tClient.proxy.set_user_data( cast(^Proxy)"
              "self.type, user_data )\n\t},\n")
    (insert "\tClient.proxy.set_user_data(cast(^Proxy)"
            interface-name ", user_data)\n}\n"))
  ;; get user data
  (if encapsulated
      (insert "\tget_user_data = #force_inline proc \"contextless\" ( self : ^"
              interface-name ") -> rawptr {\n")
    (insert interface-name "_get_user_data :: proc \"contextless\" ( "
            interface-name " : ^" interface-name " ) -> rawptr {\n"))
  (if encapsulated
      (insert "\t\treturn Client.proxy.get_user_data( cast(^Proxy)"
              "self.type )\n\t},\n")
    (insert "\treturn Client.proxy.get_user_data( cast(^Proxy)" interface-name " )\n}\n"))
  ;; get version proc
  (if encapsulated
      (insert "\tget_version = #force_inline proc \"contextless\" (self : ^"
              interface-name ") -> u32 {\n")
    (insert interface-name "_get_version :: proc \"contextless\" (" interface-name " : ^"
            interface-name ") -> u32 {\n"))
  (if encapsulated
      (insert "\t\treturn Client.proxy.get_version( cast(^Proxy)"
              "self.type)\n\t},\n")
    (insert "\treturn Client.proxy.get_version( cast(^Proxy)"
            interface-name " )\n}\n"))
  (wayland-scanner-print-odin-destroy-proc messages interface-name only-sig encapsulated)
  (cl-loop for count from 0
           for msg in messages do
           (wayland-scanner-print-odin-proc msg count interface-name protocol-name
                                            only-sig encapsulated is-wayland))
  )

(defun wayland-scanner-print-odin-proc (msg count interface-name protocol-name &optional only-sig encapsulated is-wayland)
  ;; print proc name
  (if (wl-message-description msg)
      (insert "\n/* " (wl-message-description msg) " */\n"))
  (insert (if only-sig "\t"
            (concat interface-name "_"))
          ;; its better to rewrite the whole thing instead of applying fix like this smh
          (if (and (string= interface-name "wp_presentation")
                   (string= (wl-message-name msg) "feedback"))
              "_proc" "")
          (wl-message-name msg)
          (if only-sig
              (if encapsulated " = #force_inline " " : ")
            " :: ")
          "proc \"contextless\" ("
          (if only-sig "self" interface-name) " : ^" interface-name)
  (dolist (arg (wl-message-args msg))
    (if (and (string= (wl-arg-type arg) "new_id")
             (null (wl-arg-interface arg)))
        (insert ", interface : ^Interface, version : u32, ")
      (if (not (string= (wl-arg-type arg) "new_id"))
          (insert ", " (wl-arg-name arg) " : "
                  (wayland-scanner-get-arg-type arg))
        )))
  (insert ")")
  ;; return value
  (let ((ret-arg nil))
    ;; fetch the return argument
    (dolist (arg (wl-message-args msg))
      (if (string= (wl-arg-type arg) "new_id")
          (setq ret-arg arg)))
    (if (and (not (null ret-arg))
             (null (wl-arg-interface ret-arg)))
        (insert " -> rawptr" (if (and only-sig (not encapsulated)) ",\n" "{\n"))
      (if (not (null ret-arg))
          (insert " -> ^" (wl-arg-interface ret-arg)
                  (if (and only-sig (not encapsulated)) ",\n" " {\n"))
        (insert (if (and only-sig (not encapsulated)) ",\n" " {\n"))))
    (when (or (not only-sig) encapsulated)
      (if (and ret-arg (null (wl-arg-interface ret-arg)))
          (insert (if encapsulated "\t" "") "\treturn ")
        (if ret-arg
            (insert (if encapsulated
                        (concat "\t\tClient."
                                (if (and (string= (wayland-scanner-get-interface-prefix (wl-arg-interface ret-arg)) "wl")
                                         (not (string= protocol-name "wayland")))
                                    "wayland" protocol-name) "."
                                (wayland-scanner-remove-interface-prefix (wl-arg-interface ret-arg))
                                ".type = cast(^" (wl-arg-interface ret-arg) ") ")
                      (concat "\treturn cast(^" (wl-arg-interface ret-arg) ") " )))
          "\t"))
      (insert (if (and (not only-sig) encapsulated) "\t\t" "\t") "Client.proxy.marshal_flags(")
      (insert "cast(^Proxy)"
              ;; (if (and encapsulated (not is-wayland)) "&" "")
              (if encapsulated "self.type" interface-name)
              ", "
              (int-to-string count))
      (if ret-arg
          (if (wl-arg-interface ret-arg)
              (let ((n (and (string= (wayland-scanner-get-interface-prefix (wl-arg-interface ret-arg)) "wl")
                            (not (string= protocol-name "wayland")))))
                (insert ", &Client."
                        (if n "wayland" protocol-name) "." (wayland-scanner-remove-interface-prefix
                                                            (wl-arg-interface ret-arg)) ".interface"
                        (if (or (string= protocol-name "wayland") n) "^" "")))
            (insert ", interface"))
        (insert ", nil"))
      (if (and ret-arg (null (wl-arg-interface ret-arg)))
          (insert ", version")
        (insert ", " (if encapsulated "\n\t\t\t" "") "Client.proxy.get_version(cast(^Proxy)"
                (if (and encapsulated (not is-wayland)) "&" "")
                (if encapsulated "self.interface" interface-name)
                ")"))
      (insert ", ")
      ;; TODO: get if destructor is present
      (insert (if (string= (wl-message-type msg) "destructor") "MARSHAL_FLAG_DESTROY" "0"))
      (dolist (arg (wl-message-args msg))
        (if (string= (wl-arg-type arg) "new_id")
            (if (null (wl-arg-interface arg))
                (insert ", interface.name, version")
              (insert ", nil"))
          (insert ", " (wl-arg-name arg))))
      (insert ")\n")
      (if (and ret-arg (wl-arg-interface ret-arg) encapsulated)
          (insert "\t\treturn Client."
                  (if (and (string= (wayland-scanner-get-interface-prefix (wl-arg-interface ret-arg)) "wl")
                           (not (string= protocol-name "wayland")))
                      "wayland" protocol-name)
                  "." (wayland-scanner-remove-interface-prefix (wl-arg-interface ret-arg))
                  ".type\n" ))
      (insert (if encapsulated "\t" "\n") "}" (if encapsulated ",\n" "\n"))
      ))
  )

(defun wayland-scanner-get-arg-type (arg)
  (let ((type (wl-arg-type arg)))
    (cond ((string= type "int") "i32")
          ((string= type "uint") "u32")
          ((string= type "fixed") "FIXED_T")
          ((string= type "string") "cstring")
          ((string= type "array") "^Array")
          ((string= type "fd") "i32")
          ((string= type "new_id") "u32")
          ((string= type "object") (concat "^" (wl-arg-interface arg)))
          )
    ))

(defun wayland-scanner-print-struct (messages iname type)
  (if messages
      (insert "\n" iname (if (eq type 'client)
                             "_listener :: struct {\n"
                           "_interface :: struct {\n")))
  (dolist (msg messages)
    (wayland-scanner-message-summary msg t)
    (insert "\t" (wl-message-name msg) " : proc \"c\" (")
    (if (eq type 'client)
        (insert "data : rawptr, " iname " : ^" iname)
      (insert " client : ^wl_client, resource : ^wl_resource"))
    (dolist (arg (wl-message-args msg))
      (let ((arg-type (wl-arg-type arg))
            (arg-name (wl-arg-name arg))
            (arg-interface (wl-arg-interface arg)))
        (when (eq type 'client)
          (insert ", "arg-name " : ")
          (if arg-type
              (wayland-scanner-print-struct-type arg))
          ;; TODO: server side struct procs
          (progn
            )))
      )
    (insert "),\n")
    (newline))
  (if messages (insert "}\n"))
  (when (and (eq type 'client) messages)
    (insert iname "_add_listener :: proc \"contextless\" (")
    (insert iname ": ^" iname ",\n")
    (insert "\t\tlistener : ^" iname "_listener, ")
    (insert "data : rawptr) -> i32 {\n")
    (insert "\treturn Client.proxy.add_listener(cast(^Proxy)" iname ",")
    (insert "\n\t\tcast(^[^]Implementation)listener, data)\n}\n")
    ))

(defun wayland-scanner-print-struct-type (arg)
  (let ((arg-type (wl-arg-type arg)))
    (insert
     (cond
      ((string= arg-type "int") "i32")
      ((string= arg-type "uint") "u32")
      ((string= arg-type "fixed") "FIXED_T")
      ((string= arg-type "string") "cstring")
      ((string= arg-type "array") "^Array")
      ((string= arg-type "fd") "i32")
      ((string= arg-type "new_id") "u32")
      ((string= arg-type "object")
       (if (wl-arg-interface arg)
           (concat "^" (wl-arg-interface arg))
         "rawptr"))
      (t arg-type)
      )
     )))

(defun wayland-scanner-message-summary (message indent)
  "print summary, description, since and deprecated since
of a message in comment"
  ;; (summary description since &optional indent)
  (let ((spacing (if indent "\t" ""))
        (description (wl-message-description message))
        (summary (wl-message-summary message))
        (since (wl-message-since message))
        (deprecated-since (wl-message-deprecated-since msg)))
    (if description
        (progn
          ;; (insert spacing "/* ")
          (insert spacing "/* ")
          (if summary
              (insert "   [" summary "]"))
          (insert description  " */\n"))
      )
    (if since (insert spacing "/* since " since " */\n"))
    (if deprecated-since
        (insert spacing "/* deprecated since version "
                (wl-message-deprecated-since msg) " */\n"))
    ))

(defun wayland-scanner-generate-client-bindings-misc (protocols)
  (if (not (file-directory-p "bindings"))
      (make-directory (symbol-name type)))
  (let ((directory "bindings/client"))
    (if (not (file-directory-p directory))
        (make-directory directory))
    (let ((client-utils (concat directory "/utils.odin")))
      (write-region "" nil client-utils)
      (with-temp-file client-utils
        (insert wayland-scanner-utils-definitions)
        ))
    ;; create clinet.odin file
    (with-temp-file (concat directory "/client.odin")
      ;; (insert-file-contents "client/client.odin")
      ;; (goto-char (point-max))
      (insert "#+build linux\n" "package wayland_odin\n")
      (newline)
      (insert "import \"core:reflect\"\n")
      (insert "import \"core:sys/posix\"\n")
      (insert "import \"core:log\"\n")
      (insert "import \"core:strings\"\n")
      (insert "\n@(private)")
      (insert "\nClient : client\n")
      (newline)
      (insert "@(private=\"file\")\n")
      (insert "client :: struct {\n")
      (insert "\tlib : posix.Symbol_Table,\n")
      (insert "\tis_lib_loaded : bool,\n")
      (insert "\tproxy : ProxyObject,\n")
      (insert "\tutils : UtilsProcs,\n")
      (newline)
      (cl-loop for protocol in protocols do
               (insert "\t" (wl-protocol-name protocol) " : ^"
                       (wl-protocol-name protocol) "_protocol,\n" ))
      (insert "}\n")
      (insert "\ninit :: proc () -> bool {
    Client.lib = posix.dlopen(\"libwayland-client.so\", {.NOW})
    if Client.lib == nil {
        log.error(\"Failed to load wayland client lib. Is wayland installed and WL_DISPLAY VARIABLE SET?\")
        return false
    } else {
        log.info(\"loaded wayland-client lib\")
        Client.is_lib_loaded = true
    }
    proxy_any := any {rawptr(&Client.proxy),
                      typeid_of(type_of(Client.proxy))}
    utils_any := any {rawptr(&Client.utils),
                      typeid_of(type_of(Client.utils))}")
      (insert "
    load_symbols(&proxy_any)
    load_symbols(&utils_any)\n\treturn true\n")
      (insert "}\n")
      (insert "\nneutralise :: proc () {
  if Client.is_lib_loaded {
    if posix.dlclose(Client.lib) != 0 {
      log.error(\"Failed to close shared object successfully!\")
    }
  }
}
")
      (insert "\nGetSetters :: struct ($T : typeid) {
    set_user_data : proc \"contextless\" (self : ^T, user_data : rawptr),
    get_user_data : proc \"contextless\" (self : ^T) -> rawptr,
    get_version : proc \"contextless\" (self : ^T) -> u32,
}\n")
      (insert "\nload_symbols :: proc (_struct : ^any) {
    S := reflect.struct_field_offsets(_struct.id)
    pptr : rawptr
    for func , index in reflect.struct_fields_zipped(_struct.id) {
        if func.tag != \"\" {
            cstr := strings.clone_to_cstring(string(func.tag), context.temp_allocator)
            pptr = posix.dlsym(Client.lib, cstr)
            fp := rawptr(uintptr(_struct.data) + uintptr(S[index]))
            (^rawptr)(fp)^ = pptr
            if (^rawptr)(fp)^ == nil {
                log.error(\"Failed to load \\\"\", func.tag, \" \\\"\")
            } else {
                log.info(\"Successfully loaded \\\"\", func.tag, \"\\\"\")
            }
            continue
        }
        if reflect.is_struct(func.type) {
            value := reflect.struct_field_value(_struct^, func)
            load_symbols(&value)
        }
    }
}")
      (client-proxy-procs-struct)
      (client-utils-procs-struct)
      )))

(defun client-proxy-procs-struct ()
  "Reutrn a list of client proxy procs, all of which should be loaded at runtime.
https://wayland.freedesktop.org/docs/html/apb.html "
  (insert "\nProxyObject :: struct {
  /* Translates the request given by opcode and the extra arguments into the wire format and write it to the connection buffer. */
  marshal_flags : proc \"c\" (proxy: ^Proxy , opcode: u32 , interface: ^Interface , version, flags: u32 , #c_vararg args: ..any ) -> ^Proxy \"wl_proxy_marshal_flags\",

  /* Translates the request given by opcode and the extra arguments into the wire format and write it to the connection buffer. This version takes an array of the union type wl_argument */
  marshal_array_flags : proc \"c\" (proxy: ^Proxy , opcode: u32 , interface: ^Interface , version, flags: u32 , args: ^Argument ) -> ^Proxy \"wl_proxy_marshal_array_flags\",

  /*  This proc is similar to marshal_constructor(), except it doesn't create proxies for new-id arguments. */
  marshal : proc \"c\" (proxy: ^Proxy , opcode: u32 , #c_vararg args: ..any ) \"wl_proxy_marshal\",

  /* This function is similar to proxy.marshal_array_constructor(), except it doesn't create proxies for new-id arguments. */
  marshal_array : proc \"c\" (p: ^Proxy , opcode: u32 , args: ^Argument ) \"wl_proxy_marshal_array\",

  /* This function creates a new proxy object with the supplied interface. */
  create : proc \"c\" (factory: ^Proxy , interface: ^Interface ) -> ^Proxy \"wl_proxy_create\",

  /* A proxy wrapper is type of 'struct proxy' instance that can be used when sending requests instead of using the original proxy */
  create_wrapper : proc \"c\" (proxy: rawptr ) -> rawptr \"wl_proxy_create_wrapper\",

  /* Destroy a proxy wrapper */
  wrapper_destroy : proc \"c\" (proxy_wrapper: rawptr ) \"wl_proxy_wrapper_destroy\",

  /* This function translates a request given an opcode, an interface and extra arguments to the wire format and writes it to the connection buffer. */
  marshal_constructor : proc \"c\" (proxy: ^Proxy , opcode: u32 , interface: ^Interface , #c_vararg args: ..any ) -> ^Proxy \"wl_proxy_marshal_constructor\",

  /* Translates the request given by opcode and the extra arguments into the wire format and write it to the connection buffer. */
  marshal_constructor_versioned : proc \"c\" (proxy: ^Proxy , opcode: u32 , interface: ^Interface , version: u32 , #c_vararg args: ..any ) -> ^Proxy \"wl_proxy_marshal_constructor_versioned\",

  /* Translates the request given by opcode and the extra arguments into the wire format and write it to the connection buffer. This version takes an array of the union type wl_argument. */
  marshal_array_constructor : proc \"c\" (proxy: ^Proxy , opcode: u32 , args: ^Argument , interface: ^Interface ) -> ^Proxy \"wl_proxy_marshal_array_constructor\",

  /* Destroy a proxy wrapper */
  marshal_array_constructor_versioned : proc \"c\" (proxy: ^Proxy , opcode: u32 , args: ^Argument , interface: ^Interface , version: u32 ) -> ^Proxy \"wl_proxy_marshal_array_constructor_versioned\",

  /* Destroy a proxy object. */
  destroy : proc \"c\" (proxy: ^Proxy ) \"wl_proxy_destroy\",

  /* Set proxy's listener to implementation and its user data to data. If a listener has already been set, this function fails and nothing is changed. */
  add_listener : proc \"c\" (proxy: ^Proxy , implementation: ^[^]Implementation , data: rawptr ) -> i32 \"wl_proxy_add_listener\",

  /* Gets the address to the proxy's listener; which is the listener set with add_listener. */
  get_listener : proc \"c\" (proxy: ^Proxy ) -> rawptr \"wl_proxy_get_listener\",

  /* Set proxy's listener to use dispatcher_func as its dispatcher and dispatcher_data as its dispatcher-specific implementation and its user data to data. */
  add_dispatcher : proc \"c\" (proxy: ^Proxy , dispatcher_func: dispatcher_func_t , dispather_data: rawptr , data: rawptr ) -> i32 \"wl_proxy_add_dispatcher\",

  /* Set the user data associated with proxy. When events for this proxy are received, user_data will be supplied to its listener. */
  set_user_data : proc \"c\" (proxy: ^Proxy , user_data: rawptr ) \"wl_proxy_set_user_data\",

  /* Get the user data associated with a proxy */
  get_user_data : proc \"c\" (proxy: ^Proxy ) -> rawptr \"wl_proxy_get_user_data\",

  /* Gets the protocol object version of a proxy object, or 0 if the proxy was created with unversioned API. */
  get_version : proc \"c\" (proxy: ^Proxy ) -> u32 \"wl_proxy_get_version\",

  /* Get the id of a proxy object */
  get_id : proc \"c\" (proxy: ^Proxy ) -> u32 \"wl_proxy_get_id\",

  /* Set the tag of a proxy object */
  set_tag : proc \"c\" (proxy: ^Proxy , tag: ^cstring ) -> u32 \"wl_proxy_set_tag\",

  /* Get the tag of a proxy object */
  get_tag : proc \"c\" (proxy: ^Proxy ) -> ^cstring \"wl_proxy_get_tag\",

  /* Get the interface name (class) of a proxy object */
  get_class : proc \"c\" (proxy: ^Proxy ) -> cstring \"wl_proxy_get_class\",

  /*  Assign proxy to event queue. Events coming from proxy will be queued in queue from now. If queue is NULL, then the display's default queue is set to the proxy. */
  set_queue : proc \"c\" (proxy: ^Proxy , queue: ^EventQueue ) \"wl_proxy_set_queue\",
}")
  (newline)
  )

(defun client-utils-procs-struct ()
  (insert "\nUtilsProcs :: struct {
  /* Initializs the list */
  list_init : proc \"c\" (list: ^List ) \"wl_list_init\",

  /* Inserts an element into the list, after the element represented by list */
  list_insert : proc \"c\" (list, element: ^List ) \"wl_list_insert\",

  /* Removes an element from the list */
  list_remove : proc \"c\" (element: ^List ) \"wl_list_remove\",

  /* Determines the length of the list */
  list_length : proc \"c\" (list: ^List ) -> i32 \"wl_list_length\",

  /* Determines if the list is empty */
  list_empty : proc \"c\" (list: ^List ) -> i32 \"wl_list_empty\",

  /* Inserts all of the elements of one list into another */
  list_insert_list : proc \"c\" (list, other: ^List ) \"wl_list_insert_list\",

  /* Initializes the array */
  array_init : proc \"c\" (array: ^Array ) \"wl_array_init\",

  /* Releases the array data */
  array_release : proc \"c\" (array: ^Array ) \"wl_array_release\",

  /* Increases the size of the array by size bytes */
  array_add : proc \"c\" (array: ^Array , size: uint ) -> rawptr \"wl_array_add\",

  /* Copies the contents of source to array */
  array_copy : proc \"c\" (array: ^Array ) -> i32 \"wl_array_copy\",
}")
  (newline)
  )

(defun wayland-scanner-generate-server-misc ()
  ;; spam utils.odin
  wayland-scanner-utils-definitions)

(defun make-proc (name args return-value description)
  (make-odin-proc :name name
                  :args args
                  :return-value return-value
                  :description description))

(defun make-proc-arg (name type)
  (make-proc-arg :name name :type type))

(defun wayland-scanner-print-display-procs ()
  (dolist (proc (wayland-scanner-client-display-procs-list))
    (insert "\t/* " (odin-proc-description proc) " */\n")
    (insert "\t" (odin-proc-name proc) " : proc \"c\" (")
    (dolist (a (odin-proc-args proc))
      (insert (proc-arg-name a))
      (insert " : " (proc-arg-type a) ", "))
    (insert ") \"" "wl_display_" (odin-proc-name proc) "\",\n"))
  ;;   (format t "~a" name)
  ;;   (format t ", "))
  ;; (go-back 2)
  ;; (format t ": ~a " (proc-arg-type a))
  ;; (format t ", ")
  )

(defun wayland-scanner-client-display-procs-list ()
  "Reutrn a list of display procs for client-core bindings, all of which should be loaded at runtime
https://wayland.freedesktop.org/docs/html/apb.html"
  (list
   (make-proc "connect"
              (list (make-proc-arg :name "name" :type "cstring"))
              "^wl_display"
              "Connect to the Wayland display named \"name\". If name is nil, its value
           will be replaced with the WAYLAND_DISPLAY environment variable
           if it is set, otherwise display \"wayland-0\" will be used.")
   (make-proc "connect_to_fd"
              (list (make-proc-arg :name "fd" :type "i32")) "^wl_display"
              "Connect to Wayland display on an already open fd")
   (make-proc "disconnect"
              (list (make-proc-arg :name "display" :type "^wl_display")) nil
              "Close a connection to a Wayland display")
   (make-proc "get_fd"
              (list (make-proc-arg :name "display" :type "^wl_display")) "i32"
              "Get a display context's file descriptor")
   (make-proc "dispatch"
              (list (make-proc-arg :name "display" :type "^wl_display")) "i32"
              "Process incoming events")
   (make-proc "dispatch_queue"
              (list
               (make-proc-arg :name "display" :type "^wl_display")
               (make-proc-arg :name "queue" :type "^EventQueue"))
              "i32"
              "Dispatch events in an event queue")
   (make-proc "dispatch_queue_pending"
              (list
               (make-proc-arg :name "display" :type "^wl_display")
               (make-proc-arg :name "queue" :type "^EventQueue"))
              "i32"
              "Dispatch pending events in an event queue")
   (make-proc "dispatch_pending"
              (list (make-proc-arg :name "display" :type "^wl_display")) "i32"
              "Dispatch default queue events without reading from the display fd")
   (make-proc "get_error"
              (list (make-proc-arg :name "display" :type "^wl_display"))
              "i32"
              "Retrieve the last error that occurred on a display")
   (make-proc "get_protocol_error"
              (list
               (make-proc-arg :name "display" :type "^wl_display")
               (make-proc-arg :name "interface" :type "^^Interface")
               (make-proc-arg :name "id" :type "^u32"))
              "u32"
              "Retrieves the information about a protocol error")
   (make-proc "flush"
              (list (make-proc-arg :name "display" :type "^wl_display"))
              "i32"
              "Send all buffered requests on the display to the server")
   (make-proc "roundtrip_queue"
              (list
               (make-proc-arg :name "display" :type "^wl_display")
               (make-proc-arg :name "queue" :type "^EventQueue"))
              "i32"
              "Block until all pending request are processed by the server")
   (make-proc "roundtrip"
              (list (make-proc-arg :name "display" :type "^wl_display")) "i32"
              "Block until all pending request are processed by the server")
   (make-proc "create_queue"
              (list (make-proc-arg :name "display" :type "^wl_display"))
              "^EventQueue"
              "Create a new event queue for this display")
   (make-proc "prepare_read_queue"
              (list
               (make-proc-arg :name "display" :type "^wl_display")
               (make-proc-arg :name "queue" :type "^EventQueue"))
              "i32"
              "Prepare to read events from the display's file descriptor to a queue")
   (make-proc "prepare_read"
              (list (make-proc-arg :name "display" :type "^wl_display")) "i32"
              "Prepare to read events from the display's file descriptor")
   (make-proc "cancel_read"
              (list (make-proc-arg :name "display" :type "^wl_display")) nil
              "Cancel read intention on display's fd")
   (make-proc "read_events"
              (list (make-proc-arg :name "display" :type "^wl_display")) "i32"
              "Read events from display file descriptor")
   ))

(defvar wayland-scanner-utils-definitions
  "#+build linux
package wayland_odin

import \"core:c/libc\"

Object :: struct {
    interface : ^Interface,
    implementation : Implementation,
    id : u32
}

// Destroy proxy after marshalling
MARSHAL_FLAG_DESTROY :: 1

Implementation :: proc \"c\" ()

// represents a protocol object on the client side
Proxy :: struct {}

EventQueue :: struct {}

FIXED_T :: u32

fixed_to_i32 :: #force_inline proc (n : FIXED_T) -> i32 {
    return i32(n / 256)
}

fixed_from_i32 :: #force_inline proc (n : i32) -> FIXED_T {
    return FIXED_T(n * 256)
}

fixed_to_u32 :: #force_inline proc (n : FIXED_T) -> u32 {
    return u32(n) / 256
}

fixed_from_u32 :: #force_inline proc (n : u32) -> FIXED_T {
    return FIXED_T(n * 256)
}

fixed_to_f64 :: #force_inline proc (n : FIXED_T) -> f64 {
    return f64(n) / 256.0
}

fixed_from_f64 :: #force_inline proc (n : f64) -> FIXED_T {
    return FIXED_T(n * 256.0)
}

Message :: struct {
  name, signature : cstring,
  types           : [^]^Interface,
}

Interface :: struct {
  name                  : cstring,
  version, method_count : i32,
  methods               : [^]Message,
  event_count           : i32,
  events                : [^]Message,
}

List :: struct {
  prev, next : ^List,
}

Array :: struct {
  size, alloc : uint,
  data : rawptr,
}

Argument :: struct #raw_union {
  i : u32,              /*< `int`    */
  u : u32,              /*< `uint`    */
  f : FIXED_T, fixed_t, /*< `fixed`  */
  s : cstring,          /*< `string` */
  o : ^Object,       /*< `object` */
  n : u32,              /*< `new_id` */
  a : ^Array,        /*< `array`  */
  h : i32               /*< `fd` */
}

dispatcher_func_t :: proc \"c\" (user_data, target : rawptr, opcode : u32, msg : ^Message, args : ^Argument)

log_func_t :: proc \"c\" (fmt : cstring, args : ^libc.va_list)

")

(defvar wayland-scanner-client-core-header
  "// generating client content for protocol
")

(defun wayland-scanner-get-interface (inode)
  (let ((interface (make-wl-interface)))
    ;; get interface name
    (setf (wl-interface-name interface)
          (cdr (assq 'name (xml-node-attributes inode))))
    ;; get interface version
    (setf (wl-interface-version interface)
          (cdr (assq 'version (xml-node-attributes inode))))
    ;; get interface since
    (setf (wl-interface-since interface)
          (cdr (assq 'since (xml-node-attributes inode))))
    (setq nodes (xml-node-children inode))
    (dolist (node nodes)
      (when (consp node)
        ;; get interface
        (when (string= (xml-node-name node) "description")
          (setf (wl-interface-summary interface)
                (cdr (assq 'summary (xml-node-attributes node))))
          (setf (wl-interface-description interface)
                (car (xml-node-children node))))        ;; get request
        (when (string= (xml-node-name node) "request")
          (setf (wl-interface-requests interface)
                (append (wl-interface-requests interface)
                        (list (wayland-scanner-get-message node)))))
        (when (string= (xml-node-name node) "event")
          (setf (wl-interface-events interface)
                (append (wl-interface-events interface)
                        (list (wayland-scanner-get-message node)))))
        (when (string= (xml-node-name node) "enum")
          (setf (wl-interface-enums interface)
                (append (wl-interface-enums interface)
                        (list (wayland-scanner-get-enum node))))
          )
        ))
    interface))

(defun wayland-scanner-get-message (msg)
  (let ((message (make-wl-message))
        (msg-body ))
    (setf (wl-message-name message)
          (cdr (assq 'name (xml-node-attributes msg))))
    (setf (wl-message-type message)
          (cdr (assq 'type (xml-node-attributes msg))))
    (setf (wl-message-since message)
          (cdr (assq 'since (xml-node-attributes msg))))
    (setf (wl-message-deprecated-since message)
          (cdr (assq 'deprecated-since (xml-node-attributes msg))))
    (setf msg-body (xml-node-children msg))
    (dolist (body msg-body)
      (when (consp body)
        (when (string= (xml-node-name body) "description")
          (setf (wl-message-summary message)
                (cdr (assq 'summary (xml-node-attributes body))))
          (setf (wl-message-description message)
                (car (xml-node-children body))))
        (when (string= (xml-node-name body) "arg")
          (setf (wl-message-args message)
                (append (wl-message-args message)
                        (list (wayland-scanner-get-message-arg body)))))
        ))message))

(defun wayland-scanner-get-message-arg (node)
  "return message argument object from xml parsed node"
  (let ((arg (make-wl-arg)))
    ;; get name
    (setf (wl-arg-name arg)
          (cdr (assq 'name (xml-node-attributes node))))
    ;; get summary
    (setf (wl-arg-summary arg)
          (cdr (assq 'summary (xml-node-attributes node))))
    ;; get interface
    (setf (wl-arg-interface arg)
          (cdr (assq 'interface (xml-node-attributes node))))
    ;; get type
    (setf (wl-arg-type arg)
          (cdr (assq 'type (xml-node-attributes node))))
    ;; get enum
    (setf (wl-arg-enum arg)
          (cdr (assq 'enum (xml-node-attributes node))))
    ;; get allow-null
    (setf (wl-arg-allow-null arg)
          (cdr (assq 'allow-null (xml-node-attributes node))))
    ;; get index
    (setf (wl-arg-index arg)
          (cdr (assq 'index (xml-node-attributes node))))
    arg))

(defun wayland-scanner-get-enum (node)
  (let ((enum (make-wl-enum))
        (enum-body ))
    ;; get name
    (setf (wl-enum-name enum)
          (cdr (assq 'name (xml-node-attributes node))))
    ;; get since
    (setf (wl-enum-since enum)
          (cdr (assq 'since (xml-node-attributes node))))
    ;; get bitfield
    (setf (wl-enum-bitfield enum)
          (cdr (assq 'bitfield (xml-node-attributes node))))
    (setf (wl-enum-bitfield enum)
          (cdr (assq 'bitfield (xml-node-attributes node))))
    (setf enum-body (xml-node-children node))
    (dolist (body enum-body)
      (when (consp body)
        (when (string= (xml-node-name body) "description")
          (setf (wl-enum-summary enum)
                (cdr (assq 'summary (xml-node-attributes body))))
          (setf (wl-enum-description enum)
                (car (xml-node-children body))))
        (when (string= (xml-node-name body) "entry")
          (setf (wl-enum-entries enum)
                (append (wl-enum-entries enum)
                        (list (wayland-scanner-get-enum-entry body))))
          )))enum))

(defun wayland-scanner-get-enum-entry (node)
  (let ((entry (make-wl-entry)))
    ;; get name
    (setf (wl-entry-name entry)
          (cdr (assq 'name (xml-node-attributes node))))
    ;;get value
    (setf (wl-entry-value entry)
          (cdr (assq 'value (xml-node-attributes node))))
    ;; get since
    (setf (wl-entry-since entry)
          (cdr (assq 'since (xml-node-attributes node))))
    ;; get summary
    (setf (wl-entry-summary entry)
          (cdr (assq 'summary (xml-node-attributes node))))
    ;; TODO: get description
    ;; (setf (wl-entry-description entry)
    ;;       (cdr (assq 'description (xml-node-attributes node))))
    entry))

(defun wayland-scanner-parse-xml (file)
  (let ((protocol (make-wl-protocol))
        (interface-nodes ))
    (setq parse-tree (xml-parse-file file))
    (setq protocol-node (assq 'protocol parse-tree))
    ;; get protocol name
    (setf (wl-protocol-name protocol)
          (cdr (assq 'name (xml-node-attributes protocol-node))))
    (setq interface-nodes
          (xml-get-children protocol-node 'interface))
    (dolist (node interface-nodes)
      (setf (wl-protocol-interfaces protocol)
            (append (wl-protocol-interfaces protocol)
                    (list (wayland-scanner-get-interface node)))))
    protocol))

(cl-defstruct wl-protocol
  (name "")
  ;; copyright
  (interfaces '()))

(cl-defstruct wl-interface
  (name "")
  (version "")
  (since "")
  (summary "")
  (description "")
  requests
  events
  enums
  )

(cl-defstruct wl-interface-type
  interface-name
  message-name
  args
  index)

(cl-defstruct wl-message
  name
  type
  since
  deprecated-since
  summary
  description
  args)

(cl-defstruct wl-arg
  name
  summary
  interface
  type
  enum
  allow-null
  index)

(cl-defstruct wl-enum
  name
  summary
  description
  since
  bitfield
  entries)

(cl-defstruct wl-entry
  name
  value
  since
  summary
  description)

(cl-defstruct proc-arg
  name
  type)

(cl-defstruct odin-proc
  name
  args
  return-value
  description)
