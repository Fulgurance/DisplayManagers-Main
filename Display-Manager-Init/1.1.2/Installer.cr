class Target < ISM::Software
    
    def prepareInstallation
        super

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}etc/conf.d")
        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}usr/bin")

        displayManagerData = <<-CODE
        CHECKVT=7
        DISPLAYMANAGER=""
        CODE
        fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}etc/conf.d/display-manager",displayManagerData)

        prepareOpenrcServiceInstallation(   path:   "#{buildDirectoryPath}/Display-Manager-Setup-Init.d",
                                            name:   "display-manager-setup")
        prepareOpenrcServiceInstallation(   path:   "#{buildDirectoryPath}/Display-Manager-Init.d",
                                            name:   "display-manager")

        copyFile(   "#{buildDirectoryPath}/startDM",
                    "#{builtSoftwareDirectoryPath}#{rootPath}usr/bin/startDM")
    end

    def deploy
        super


        if autoDeployServices
            runRcUpdateCommand("add display-manager default")
        end
    end

end
