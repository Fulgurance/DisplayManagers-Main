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

        prepareOpenrcServiceInstallation(   path:   "#{buildPath}/Display-Manager-Setup-Init.d",
                                            name:   "display-manager-setup")
        prepareOpenrcServiceInstallation(   path:   "#{buildPath}/Display-Manager-Init.d",
                                            name:   "display-manager")

        copyFile(   path: "#{buildPath}/startDM",
                    targetPath: "#{stagedPath}usr/bin/startDM")
    end

    def deploy
        super


        if autoDeployServices
            runRcUpdateCommand(arguments: "add display-manager default")
        end
    end

end
