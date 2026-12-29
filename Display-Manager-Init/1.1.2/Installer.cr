class Target < ISM::Software

    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}etc/conf.d")
        createDirectory(path: "#{stagedPath}usr/bin")

        displayManagerData = <<-CODE
        CHECKVT=7
        DISPLAYMANAGER=""
        CODE
        writeFile(path: "#{stagedPath}etc/conf.d/display-manager",data: displayManagerData)

        copyFile(   path: "#{inSourceBuildPath}/startDM",
                    targetPath: "#{stagedPath}usr/bin/startDM")
    end

end
