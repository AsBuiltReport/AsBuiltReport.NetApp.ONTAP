function Get-AbrOntapVserverSmbDiagram {
    <#
    .SYNOPSIS
        Used by As Built Report to build a NetApp ONTAP Vserver SMB diagram
    #>
    [CmdletBinding()]
    param (
        [Parameter (
            Position = 0,
            Mandatory)]
        [string]
        $Vserver
    )

    begin {
        Write-PScriboMessage "Generating SMB Diagram for $Vserver."
        $RootPath = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
        [System.IO.FileInfo]$IconPath = Join-Path $RootPath 'icons'
        $IconDebug = [bool]$Options.EnableDiagramDebug
        if ($Options.DiagramTheme -eq 'Black') {
            $Edgecolor = 'White'
            $FontColor = 'White'
        } elseif ($Options.DiagramTheme -eq 'Neon') {
            $Edgecolor = 'gold2'
            $FontColor = 'gold2'
        } else {
            $Edgecolor = '#71797E'
            $FontColor = '#111827'
        }
        $IconStyles = @{
            Port = @{ IconType = 'Ontap_Network_Port'; Background = '#F1F5F9'; Border = '#64748B' }
            Lif = @{ IconType = 'Ontap_Network_Nic'; Background = '#DBEAFE'; Border = '#2563EB' }
            Volume = @{ IconType = 'Ontap_Volume'; Background = '#DCFCE7'; Border = '#16A34A' }
            Qtree = @{ IconType = 'Ontap_Qtree'; Background = '#FEF3C7'; Border = '#D97706' }
            Share = @{ IconType = 'Ontap_Share'; Background = '#F3E8FF'; Border = '#9333EA' }
        }
        if ($Options.DiagramTheme -eq 'Black') {
            foreach ($Style in $IconStyles.Values) {
                $Style.Background = '#1F2937'
            }
        } elseif ($Options.DiagramTheme -eq 'Neon') {
            foreach ($Style in $IconStyles.Values) {
                $Style.Background = 'grey14'
                $Style.Border = 'gold2'
            }
        }
    }

    process {
        try {
            $SmbLifs = @(Get-NcNetInterface -VserverContext $Vserver -Controller $Array |
                Where-Object { $_.Role -eq 'data' -and $_.DataProtocols -contains 'cifs' })
            if (-not $SmbLifs) {
                return
            }

            $Shares = @(Get-NcCifsShare -VserverContext $Vserver -Controller $Array)
            if (-not $Shares) {
                Write-PScriboMessage "No SMB shares found for $Vserver; skipping SMB diagram."
                return
            }

            $Volumes = @(Get-NcVol -VserverContext $Vserver -Controller $Array |
                Where-Object { $_.Name -in $Shares.Volume })
            if (-not $Volumes) {
                Write-PScriboMessage "No volumes matching SMB shares found for $Vserver; skipping SMB diagram."
                return
            }

            $Shares = @($Shares | Where-Object { $_.Volume -in $Volumes.Name })
            $Qtrees = @(Get-NcQtree -VserverContext $Vserver -Controller $Array |
                Where-Object { $_.Volume -in $Volumes.Name -and $null -ne $_.Qtree })
            $QtreeNodes = @{}
            $QtreeRecords = @()
            $ShareAssignments = @()
            foreach ($Volume in $Volumes) {
                $VolumeRootPath = "/$($Volume.Name)"
                $VolumeQtrees = @($Qtrees | Where-Object { $_.Volume -eq $Volume.Name })
                $VolumeShares = @($Shares | Where-Object { $_.Volume -eq $Volume.Name })
                foreach ($Share in $VolumeShares) {
                    if (-not $VolumeQtrees) {
                        $ShareAssignments += [pscustomobject]@{
                            Share = $Share
                            VolumeName = $Volume.Name
                            QtreeNodeName = $null
                        }
                        continue
                    }

                    $SharePath = ([string]$Share.Path).Replace('\', '/').TrimEnd('/')
                    if ($SharePath.StartsWith('/vol/', [System.StringComparison]::OrdinalIgnoreCase)) {
                        $SharePath = "/$($SharePath.Substring(5))"
                    }
                    if (-not $SharePath -or $SharePath -eq '/') {
                        $SharePath = $VolumeRootPath
                    } elseif (
                        -not (
                            $SharePath.Equals($VolumeRootPath, [System.StringComparison]::OrdinalIgnoreCase) -or
                            $SharePath.StartsWith(
                                "$VolumeRootPath/",
                                [System.StringComparison]::OrdinalIgnoreCase
                            )
                        )
                    ) {
                        $SharePath = "$VolumeRootPath/$($SharePath.TrimStart('/'))"
                    }

                    $QtreeCandidates = foreach ($Qtree in $VolumeQtrees) {
                        $QtreePath = $VolumeRootPath
                        if (-not [string]::IsNullOrWhiteSpace([string]$Qtree.Qtree)) {
                            $QtreePath = "$QtreePath/$($Qtree.Qtree)"
                        }
                        if (
                            $SharePath.Equals($QtreePath, [System.StringComparison]::OrdinalIgnoreCase) -or
                            $SharePath.StartsWith(
                                "$QtreePath/",
                                [System.StringComparison]::OrdinalIgnoreCase
                            )
                        ) {
                            [pscustomobject]@{
                                Qtree = $Qtree
                                PathLength = $QtreePath.Length
                            }
                        }
                    }
                    $QtreeMatch = $QtreeCandidates |
                        Sort-Object -Property PathLength -Descending |
                        Select-Object -First 1
                    if (-not $QtreeMatch) {
                        $QtreeMatch = [pscustomobject]@{
                            Qtree = [pscustomobject]@{
                                Volume = $Volume.Name
                                Qtree = ''
                                Status = 'Unknown'
                                SecurityStyle = 'Unknown'
                            }
                        }
                    }

                    $QtreeKey = "$($Volume.Name)|$($QtreeMatch.Qtree.Qtree)"
                    if (-not $QtreeNodes.ContainsKey($QtreeKey)) {
                        $QtreeNodeName = "SmbQtree$($QtreeRecords.Count)"
                        $QtreeNodes[$QtreeKey] = $QtreeNodeName
                        $QtreeRecords += [pscustomobject]@{
                            NodeName = $QtreeNodeName
                            VolumeName = $Volume.Name
                            Qtree = $QtreeMatch.Qtree
                        }
                    }
                    $ShareAssignments += [pscustomobject]@{
                        Share = $Share
                        VolumeName = $Volume.Name
                        QtreeNodeName = $QtreeNodes[$QtreeKey]
                    }
                }
            }

            $PortKeys = @($SmbLifs | ForEach-Object { "$($_.CurrentNode)|$($_.CurrentPort)" })
            $NetPorts = @(Get-NcNetPort -Controller $Array |
                Where-Object { "$($_.Node)|$($_.Port)" -in $PortKeys })
            $SmbDiagramSummary = "SMB diagram inputs for ${Vserver}: " +
                "$($SmbLifs.Count) LIFs, $($Shares.Count) shares, " +
                "$($Volumes.Count) volumes, $($QtreeRecords.Count) qtrees."
            Write-PScriboMessage $SmbDiagramSummary

            $EdgeParams = @{
                EdgeColor = $Edgecolor
                Arrowhead = 'normal'
                Arrowtail = 'none'
                EdgeLength = 2
                GraphvizAttributes = @{ style = 'filled' }
            }
            $LegendItems = @(
                @{ Label = 'Port'; Style = $IconStyles.Port }
                @{ Label = 'LIF'; Style = $IconStyles.Lif }
                @{ Label = 'Volume'; Style = $IconStyles.Volume }
                @{ Label = 'Qtree'; Style = $IconStyles.Qtree }
                @{ Label = 'Share'; Style = $IconStyles.Share }
            )
            $LegendCells = foreach ($Item in $LegendItems) {
                '<TD BGCOLOR="{0}"><FONT COLOR="{1}">&#9632;</FONT> <B>{2}</B></TD>' -f `
                    $Item.Style.Background, $Item.Style.Border, $Item.Label
            }
            $HTMLLegend = '<TABLE BORDER="0" CELLBORDER="0" CELLSPACING="4"><TR>' +
                ($LegendCells -join '') + '</TR></TABLE>'

            SubGraph SmbDiagram -Attributes @{
                Label = $HTMLLegend
                fontsize = 14
                labelloc = 't'
                labeljust = 'c'
                style = 'invis'
                color = 'transparent'
            } {
                $PortNodes = @{}
                $PortNodeNames = @()
                $LifNodeNames = @()
                $LifIndex = 0
                foreach ($Lif in $SmbLifs) {
                    $PortKey = "$($Lif.CurrentNode)|$($Lif.CurrentPort)"
                    if (-not $PortNodes.ContainsKey($PortKey)) {
                        $Port = $NetPorts | Where-Object {
                            $_.Node -eq $Lif.CurrentNode -and $_.Port -eq $Lif.CurrentPort
                        } | Select-Object -First 1
                        $PortNodeName = "SmbPort$($PortNodes.Count)"
                        $PortNodes[$PortKey] = $PortNodeName
                        $PortInfo = [ordered]@{
                            Node = $Lif.CurrentNode
                            Port = $Lif.CurrentPort
                        }
                        if ($Port) {
                            $PortInfo['Type'] = $Port.PortType
                            $PortInfo['Link'] = $Port.LinkStatus
                        }
                        $PortNodeNames += $PortNodeName
                        Add-NodeIcon -Name $PortNodeName -LabelName $Lif.CurrentPort -ImagesObj $Images `
                            -IconType $IconStyles.Port.IconType -Align 'Center' -IconDebug $IconDebug `
                            -AditionalInfo $PortInfo -IconPath $IconPath -ImageSizePercent 55 -FontSize 14 `
                            -FontColor $FontColor -TableBorder 1 -TableBorderColor $IconStyles.Port.Border `
                            -TableBackgroundColor $IconStyles.Port.Background `
                            -CellBackgroundColor $IconStyles.Port.Background `
                            -NodeObject
                    }

                    $LifNodeName = "SmbLif$LifIndex"
                    $LifNodeNames += $LifNodeName
                    $LifStatus = switch ([string]$Lif.AdministrativeStatus) {
                        'up' { 'Up' }
                        'down' { 'Down' }
                        default { 'Unknown' }
                    }
                    $LifInfo = [ordered]@{
                        IP = $Lif.Address
                        Status = $LifStatus
                    }
                    Add-NodeIcon -Name $LifNodeName -LabelName $Lif.InterfaceName -ImagesObj $Images `
                        -IconType $IconStyles.Lif.IconType -Align 'Center' -IconDebug $IconDebug `
                        -AditionalInfo $LifInfo -IconPath $IconPath -ImageSizePercent 55 -FontSize 14 `
                        -FontColor $FontColor -TableBorder 1 -TableBorderColor $IconStyles.Lif.Border `
                        -TableBackgroundColor $IconStyles.Lif.Background `
                        -CellBackgroundColor $IconStyles.Lif.Background `
                        -NodeObject
                    Add-NodeEdge -From $PortNodes[$PortKey] -To $LifNodeName -EdgeLabel 'hosts' @EdgeParams
                    $LifIndex++
                }

                $VolumeNodes = @{}
                $VolumeNodeNames = @()
                foreach ($Volume in $Volumes) {
                    $VolumeNodeName = "SmbVolume$($VolumeNodes.Count)"
                    $VolumeNodes[$Volume.Name] = $VolumeNodeName
                    $VolumeNodeNames += $VolumeNodeName
                    $VolumeAssignments = @($ShareAssignments |
                        Where-Object { $_.VolumeName -eq $Volume.Name })
                    $VolumeInfo = [ordered]@{
                        Shares = $VolumeAssignments.Count
                        Qtrees = @($VolumeAssignments |
                            Where-Object { $_.QtreeNodeName } |
                            Select-Object -ExpandProperty QtreeNodeName -Unique).Count
                    }
                    Add-NodeIcon -Name $VolumeNodeName -LabelName $Volume.Name -ImagesObj $Images `
                        -IconType $IconStyles.Volume.IconType -Align 'Center' -IconDebug $IconDebug `
                        -AditionalInfo $VolumeInfo -IconPath $IconPath -ImageSizePercent 55 -FontSize 14 `
                        -FontColor $FontColor -TableBorder 1 -TableBorderColor $IconStyles.Volume.Border `
                        -TableBackgroundColor $IconStyles.Volume.Background `
                        -CellBackgroundColor $IconStyles.Volume.Background `
                        -NodeObject
                    foreach ($LifNodeName in $LifNodeNames) {
                        Add-NodeEdge -From $LifNodeName -To $VolumeNodeName `
                            -EdgeLabel 'SMB access' @EdgeParams
                    }
                }

                $QtreeNodeNames = @()
                foreach ($QtreeRecord in $QtreeRecords) {
                    $Qtree = $QtreeRecord.Qtree
                    $QtreeNodeNames += $QtreeRecord.NodeName
                    $QtreeLabel = if ([string]::IsNullOrWhiteSpace([string]$Qtree.Qtree)) {
                        'Volume root'
                    } else {
                        $Qtree.Qtree
                    }
                    $QtreeInfo = [ordered]@{
                        Status = $Qtree.Status
                        'Security Style' = $Qtree.SecurityStyle
                    }
                    Add-NodeIcon -Name $QtreeRecord.NodeName -LabelName $QtreeLabel -ImagesObj $Images `
                        -IconType $IconStyles.Qtree.IconType -Align 'Center' -IconDebug $IconDebug `
                        -AditionalInfo $QtreeInfo -IconPath $IconPath -ImageSizePercent 55 -FontSize 14 `
                        -FontColor $FontColor -TableBorder 1 -TableBorderColor $IconStyles.Qtree.Border `
                        -TableBackgroundColor $IconStyles.Qtree.Background `
                        -CellBackgroundColor $IconStyles.Qtree.Background `
                        -NodeObject
                    Add-NodeEdge -From $VolumeNodes[$QtreeRecord.VolumeName] -To $QtreeRecord.NodeName `
                        -EdgeLabel 'contains' @EdgeParams
                }

                $ShareNodeNames = @()
                $ShareIndex = 0
                foreach ($ShareAssignment in $ShareAssignments) {
                    $Share = $ShareAssignment.Share
                    $ShareNodeName = "SmbShare$ShareIndex"
                    $ShareNodeNames += $ShareNodeName
                    $ShareProperties = if ($Share.ShareProperties) {
                        $Share.ShareProperties -join ', '
                    } else {
                        'None'
                    }
                    $ShareInfo = [ordered]@{
                        Path = $Share.Path
                        Properties = $ShareProperties
                    }
                    Add-NodeIcon -Name $ShareNodeName -LabelName $Share.ShareName -ImagesObj $Images `
                        -IconType $IconStyles.Share.IconType -Align 'Center' -IconDebug $IconDebug `
                        -AditionalInfo $ShareInfo -IconPath $IconPath -ImageSizePercent 55 -FontSize 14 `
                        -FontColor $FontColor -TableBorder 1 -TableBorderColor $IconStyles.Share.Border `
                        -TableBackgroundColor $IconStyles.Share.Background `
                        -CellBackgroundColor $IconStyles.Share.Background `
                        -NodeObject
                    $ShareParentNodeName = if ($ShareAssignment.QtreeNodeName) {
                        $ShareAssignment.QtreeNodeName
                    } else {
                        $VolumeNodes[$ShareAssignment.VolumeName]
                    }
                    Add-NodeEdge -From $ShareParentNodeName -To $ShareNodeName `
                        -EdgeLabel 'shared as' @EdgeParams
                    $ShareIndex++
                }

                if ($PortNodeNames) { Rank -Nodes $PortNodeNames }
                if ($LifNodeNames) { Rank -Nodes $LifNodeNames }
                if ($VolumeNodeNames) { Rank -Nodes $VolumeNodeNames }
                if ($QtreeNodeNames) { Rank -Nodes $QtreeNodeNames }
                if ($ShareNodeNames) { Rank -Nodes $ShareNodeNames }
            }
        } catch {
            Write-PScriboMessage -IsWarning `
                "Unable to generate the SMB diagram for ${Vserver}: $($_.Exception.Message)"
        }
    }

    end {}
}
