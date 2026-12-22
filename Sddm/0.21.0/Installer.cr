class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super
    end
    
    def configure
        super

        runCmakeCommand(arguments:  "-DCMAKE_INSTALL_PREFIX=/usr                                        \
                                    -DCMAKE_POLICY_VERSION_MINIMUM=3.5                                  \
                                    -DRUNTIME_DIR=/run/sddm                                             \
                                    -DDATA_INSTALL_DIR=/usr/share/sddm                                  \
                                    -DDBUS_CONFIG_FILENAME=sddm_org.freedesktop.DisplayManager.conf     \
                                    -DENABLE_JOURNALD=OFF                                               \
                                    -DENABLE_PAM=#{option(name: "Linux-Pam") ? "ON" : "OFF"}                  \
                                    -DNO_SYSTEMD=#{option(name: "Systemd") ? "ON" : "OFF"}                    \
                                    -DUSE_ELOGIND=#{option(name: "Elogind") ? "ON" : "OFF"}                   \
                                    -DCMAKE_BUILD_TYPE=Release                                          \
                                    -DBUILD_WITH_QT6=ON                                                 \
                                    -DBUILD_TESTING=OFF                                                 \
                                    ..",
                        path:       buildPath)
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}etc")

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)

        sddmConfData = <<-CODE
        [General]
        InputMethod=
        [Theme]
        Current=breeze
        [X11]
        EnableHiDPI=true
        [Wayland]
        EnableHiDPI=true
        CODE
        writeFile(path: "#{stagedPath}etc/sddm.conf",data: sddmConfData)

        if option(name: "Linux-Pam")
            createDirectory(path: "#{stagedPath}etc/pam.d")

            sddmData = <<-CODE
            auth     requisite      pam_nologin.so
            auth     required       pam_env.so
            auth     optional       pam_kwallet5.so

            auth     required       pam_succeed_if.so uid >= 1000 quiet
            auth     include        system-auth

            account  include        system-account
            password include        system-password

            session  required       pam_limits.so
            session  include        system-session
            session  optional       pam_kwallet5.so auto_start
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/sddm",data: sddmData)

            sddmAutologinData = <<-CODE
            auth     requisite      pam_nologin.so
            auth     required       pam_env.so
            auth     required       pam_succeed_if.so uid >= 1000 quiet
            auth     required       pam_permit.so
            auth     optional       pam_kwallet5.so

            account  include        system-account

            password required       pam_deny.so

            session  required       pam_limits.so
            session  include        system-session
            session  optional       pam_kwallet5.so auto_start
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/sddm-autologin",data: sddmAutologinData)

            sddmGreeterData = <<-CODE
            auth     required       pam_env.so
            auth     required       pam_permit.so

            account  required       pam_permit.so
            password required       pam_deny.so
            session  required       pam_unix.so
            -session optional       pam_systemd.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/sddm-greeter",data: sddmGreeterData)
        end

        createSymlink(   target: "login",
                    path:   "#{stagedPath}etc/pam.d/system-login",
                    type:   :symbolicLink)

        if !option(name: "Breeze")
            deleteDirectory(path: "#{stagedPath}usr/share/sddm/themes/breeze")
        end

        if !option(name: "Elarun")
            deleteDirectory(path: "#{stagedPath}usr/share/sddm/themes/elarun")
        end

        if !option(name: "Maldives")
            deleteDirectory(path: "#{stagedPath}usr/share/sddm/themes/maldives")
        end

        if !option(name: "Maya")
            deleteDirectory(path: "#{stagedPath}usr/share/sddm/themes/maya")
        end
    end

end
