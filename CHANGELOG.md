# :arrows_counterclockwise: NetApp ONTAP Storage As Built Report Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).


## [0.6.15] - 2026-11-28

### Added

- Add iSCSI, NFS, and SMB diagram generation functions for As Built Report
  - Vserver iSCSI
  - Vserver FCP
  - Vserver NFS
  - Vserver CIFS

### Changed

- Bump module version to v0.6.15
- Bump AsBuiltReport.Core module requirement to v1.6.5
- Bump AsBuiltReport.Diagram module requirement to v1.0.13
- Bump AsBuiltReport.Chart module requirement to v0.3.5

## [0.6.14] - 2026-10-26

### Added

- Add Get-AbrOntapLog cmdlet to retrieve diagnostic logs about the report generation process for troubleshooting purposes

### Changed

- Bump module version to v0.6.14
- Bump AsBuiltReport.Diagram module requirement to v1.0.12
- Bump AsBuiltReport.Chart module requirement to v0.3.4
- Enhanced report section titles for clarity and consistency
- Improved diagram export functionality with aspect ratio adjustments
- Corrected SnapLock capitalization in various function outputs and messages
- Updated health check section titles for better readability
- Refined iSCSI and NVMe service section titles for consistency
- Improved Consistency Group section
- Improved Network diagram to better display Ifgrp ports and their associated Vlan\LIFs
- Update diagram export functions for improved styling and edge handling
- Bump Github Actions to use latest version for checkout and PSScriptAnalyzer actions

### Fixed

- Fix issue in Get-AbrOntapVserverSubsystem where subsystem information may not be retrieved correctly for certain ONTAP versions

## [0.6.13] - 2026-03-17

### Fixed

- Fix typo in function name for special character removal in Get-AbrOntapVserverDiagram
- Fix issue preventing report to finish

## [0.6.12] - 2026-03-16

### Added

- Add Vserver resources diagram showing SVM information, allocated aggregates, and network interfaces (LIFs)
- Add Network ports diagram showing all network ports and their associated LIFs
- Add Volume resources usage to the vserver diagram
- Add node owner (Home Node) to network interface tables (Vserver, Cluster, Management, Intercluster, and Data network interfaces)
- Add Health Check best practices for Network Broadcast Domains
- Add Health Check best practices for NTP configuration
  - Recommend multiple NTP servers for redundancy
- Add Per Volume export policy information
- Add `Node Name` to FCP Interfaces section in FCP Vserver configuration
- Apply powershell best practices
- Add ConvertTo-HashToYN function
- Add EMS configuration setting health check
- Add support for charts
  - Aggregate Usage
  - Per Node Disk Assignment

### Changed

- Migrate from Diagrammer.Core to AsBuiltReport.Diagram for diagram generation
- Bump AsBuiltReport.Chart module requirement to v0.3.0
- Bump AsBuiltReport.Core module requirement to v1.6.2
- Bump NetApp.ONTAP module requirement to v9.18.1.2601
- Bump module version to v0.6.12
- Update github actions to use latest version
- Export diagrams by default
- Improved Cluster diagram to show Broadcast Domains and network ports per node
- Reorganize module structure - moved module files to AsBuiltReport.System.Resources/ subdirectory

### Fixed

- Fix snapshot reserve space health check to use correct calculation method
- Enhance Get-AbrOntapNodesSP function with detailed service-processor information
- Fix model property assignment in Get-AbrOntapStorageAggrDiagram function
- Fix Volume SnapShot Configuration section showing healthcheck for non violated item
- Fix CodeQL analysis issues 27
- Fix diagram size not respecting document border size
- Fix HealthCheck - Volume without deduplication section displaying incorrect values
- Fix type conversion for volume usage percentage checks in Get-AbrOntapVserverVolume function
- Fix: Join management addresses into a comma-separated string in cluster and node diagrams

### Removed

- Removed Pwsh v5.1 support

## [0.6.11] - 2025-11-07

### Added

- Add Health Check best practices for general Ontap configurations
- Add sponsorship information
- Add Dependabot configuration for module dependencies

### Changed

- Update health check messages to use "in" instead of "on" for consistency in reporting
- Refactor Get-AbrOntapNodeAggrDiagram to handle aggregate state correctly
- Refactor Get-AbrOntapNodeAggrDiagram to handle used space calculation correctly

## [0.6.10] - 2025-10-27

### Added

- Add WaterMarkFontOpacity parameter to Export-AbrOntapDiagram function

### Changed

- Refactor Export-AbrOntapDiagram to handle image format for Unix platforms and improve error messaging
- Bump Diagrammer.Core module requirement to v0.2.33
- Bump module version to v0.6.10
- Refactor Get-NetAppOntapAPI to streamline certificate validation for Unix platforms
- Update SignatureLogoName in Export-AbrOntapDiagram function for consistency

### Fixed

- Fix Get-AbrOntapStorageAggrDiagram for drawing node management and aggregate storage relationships correctly.

## [0.6.9] - 2025-10-21

### Changed

- General code cleanup/improvements
- Add Bluesky post action to release workflow
- Increased Required Modules version:
  - Diagrammer.Core v0.2.32
  - NetApp.Ontap v9.17.1.2509
  - AsBuiltReport.Core v1.5.0
- Refactor Get-NetAppOntapAPI to handle Unix platform and improve error handling in Invoke-AsBuiltReport.NetApp.ONTAP
- Refactor Export-AbrOntapDiagram to handle image format for Unix platforms and improve error messaging

### Fixed

- Fix issue where cluster replication diagram generation fails if no replication relationships are found.
- Fix issue where certain sections of the report may not render correctly on Unix-based systems.
- Close [#58](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/58)
- Fix Get-AbrOntapStorageAggrDiagram for drawing node management and aggregate storage relationships correctly.

## [0.6.8] - 2025-08-18

### Added

- Add Infrastructure diagram support
  - Cluster
  - Storage Aggretates (Tiers)
  - Replication
- Added various icon files for report generation.

### Changed

- Improved Invoke-AsBuiltReport.NetApp.ONTAP.ps1 to provide better user feedback and check for module versions.
- Refactor and enhance ONTAP report generation scripts
- Updated Get-AbrOntapClusterHA.ps1 to remove unnecessary string conversion to uppercase for HA Mode and HA State.
- Modified Get-AbrOntapNetworkRoute.ps1 and Get-AbrOntapNetworkRouteLifs.ps1 to remove uppercase conversion for Address Family.
- Enhanced Get-AbrOntapRepRelations.ps1 to handle empty Schedule and Status fields more gracefully.
- Updated Get-AbrOntapVserverCIFSSummary.ps1 to remove uppercase conversion for Status.
- Improved Invoke-AsBuiltReport.NetApp.ONTAP.ps1 to provide better user feedback and check for module versions.

### Fixed

- Fix [#51](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/51)

## [0.6.7] - 2024-08-09

### Added

- Initial Vserver NVME support
- Added option for MetroCluster vserver exclusions (*.mc) @MicKBfr

### Changed

- Update the Eomm/why-don-t-you-tweet action to v2.0.0
- General code cleanup/improvements
- Increased Required Modules version:
  - AsBuiltReport.Core v1.4.0
  - NetApp.Ontap v9.15.1.2407

### Fixed

- Fix [#40](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/40)
- Fix [#41](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/41)
- Fix [#42](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/42)
- Fix [#43](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/43)

## [0.6.6] - 2023-08-07

### Changed

- Improved bug and feature request templates
- Changed default logo from NetApp to the AsBuiltReport logo due to licensing requirements
- Changed default report style font to 'Segoe Ui'
- Changed Required Modules to AsBuiltReport.Core v1.3.0

### Fixed

- Fix [#35](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/35)

## [0.6.5] - 2022-11-06

### Added

- Added aggregate spare reporting [#26](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/26)
- Added Ontap Multi Admin Approval [#29](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/29)
- Added Consistency Group Support [#28](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/28)
- Added Audit Logs Support [#31](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/31)
- Added Audit log destination [#30](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/30)

### Fixed

- Fix #22
- Fix #23
- Fix #24
- Close #29
- Close #26
- Close #28
- Close #30
- Close #31
- Fixed SNMP section not shown in report.

## [0.6.4] - 2022-05-14

### Added

- Added Option to allow Vserver (SVM) filtering.

### Changed

- Migrated Sample Report URL to htmlpreview.github.io
- The minimum requirement for the AsBuiltReport.Core module has been increased to version 1.2.0.
- The minimum requirement for the NetApp.ONTAP module has been increased to version 9.10.1.2111

## [0.6.3] - 2022-01-31

### Changed

- Implemented better error handling.

## [0.6.2] - 2022-01-12

### Added

- Added more health check discovery.

### Changed

- Removes unneeded paragraph section.

### Fixed

- Fix for table caption error message "List table captions are only supported on tables with a single row"

## [0.6.1] - 2021-12-02

### Added

- None

### Changed

- Updated Changelog to reflect v0.6.0 changes

### Fixed

- None

## [0.6.0] - 2021-12-02

### Added

- Added Vserver CIFS Client Session information.
- Added Storage Aggregate Option Information.

### Changed

- The network section has been changed to show the content per node.
- Updated HTML Sample Report.
- Implemented the ability to specify the InfoLevel option.

### Fixed

- Fix Volume SnapShot Section logic to display content only when there are snapshots data available.

## [0.5.0] - 2021-10-11

### Added

- Added function to convert from empty content to "-".

### Changed

- Changed main report to use per Node/Vserver filtering.
- Changed Get-NetAppOntapAPI function to allow per Vserver Filtering.

### Fixed

- Fix to better detect unhealthy node.
- Fix for ASUP Health Check.

## [0.4.0] - 2021-09-22

- Add additional health check section support
- Added function to convert from True/False to Yes/No
- Implement a function to convert from T/F to Y/N
- Use HTTPS to connect to the Array (by Default)
- Add default option to the Switch cases.

### Changed

- Update Document Style colors

### Fixed

- Fix code to better support Powershell v5.X ([Fix #3](https://github.com/AsBuiltReport/AsBuiltReport.NetApp.ONTAP/issues/3))

## [0.3.0] - 2021-09-01

### Changed in [0.3.0]

- Add aditional halthCheck section support
- Added aditional node section items:
  - Added node vol0 information and healthcheck
- Added aditional storage section items:
  - Added failed disk healthCheck
  - Added shelf inventory
  - Added cloud tier (Fabric Pool)
  - Added fabriPool object store configuration information
- Added aditional network section items:
  - Added IPSpace, Ifgrp, Vlan, Broadcast Domain, Subnet and Routes section support
    - Added per network interface routes information
  - Added network interfaces (Cluster, Management, Intercluster & Data) information and healthcheck
- Added network section:
  - Added SVM Status, Storage Volumes, Volumes QoS Policy, FlexGroup Volumes, Flexclone, Flexcache, Volumes Snapshot, Qtree & Quota
    - Added vserver protocol support (Cifs, NFs, FCP, ISCSI & S3)
      - Added protocol healthcheck support
- Added replication section:
  - Added cluster peer information
  - Added vserver peer information
  - Added SnapMirror/SnapVault information and healthcheck
  - Added ontap mediators information and healthcheck
- Added efficiency section:
  - Added aggregate efficiency information and healthcheck
  - Added volume efficiency information and healthcheck
- Added security section:
  - Added local user information and healthcheck
  - Added vserver ssl certificate information
  - Added Key Management Service (KMS) information and healthcheck
  - Added aggregate encryption (NAE) information
  - Added volume encryption (NVE)
  - Added snaplock information
- Added system configuration section:
  - Added system image configuration information
  - Added system web service information
  - Added dns configuration information
  - Added snmp configuration information
  - Added configuration backup information and healthcheck
  - Added ems configuration information
  - Added ntp and timezone configuration information
- Fix code logic to better detect of un-configured features
- Add fix for powershell v6+ support
- Add GitHub release workflow
- Update NetApp style script to align with NetApp branding colours & guidelines
- Update README & CHANGELOG
- Correct module version in module manifest

## [0.2.0] - 2021-06-26

### Changed in [0.2.0]

- Add HealthCheck Support
- Add Report Info for Disk,License,Shelf,Service-Processor & AutoSupport
- Fix Code Indentation
- Add Report Sample Images and HTML file

## [0.1.0] - 2021-06-14

### Changed in [0.1.0]

- Initial Report structure creation
