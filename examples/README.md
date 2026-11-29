<h1 align="center">
  <br>
  <a href="http://Celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.MyITProcess/refs/heads/main/.github/images/PoSHGallery_Celerium.MyITProcess.png" alt="_CeleriumDemo" width="200"></a>
  <br>
  Celerium.MyITProcess_Examples
  <br>
</h1>

---

## Examples

- :book: Project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.MyITProcess/)
- :book: MyITProcess's REST API documentation can be found [here](https://reporting.live.myitprocess.com/index.html)

Every example only uses read-only (GET) requests and needs version 2.0.0 or later of the module.

|Script                                                                  |Description                                                                          |
|------------------------------------------------------------------------|-------------------------------------------------------------------------------------|
|[Invoke-ClientOverviewExample.ps1](Invoke-ClientOverviewExample.ps1)    |Returns every active client with its alignment score & open recommendations         |
|[Get-MyITProcessClientsReport](Get-MyITProcessClientsReport)            |Creates a CSV & HTML report of every client                                          |
|[Get-MyITProcessReviewsReport](Get-MyITProcessReviewsReport)            |Creates a CSV & HTML report of every review                                          |
|[Get-MyITProcessUsersReport](Get-MyITProcessUsersReport)                |Creates a CSV & HTML report of every user                                            |

```posh
# The base uri & API key can also come from Export-MyITProcessModuleSettings or the MYITPROCESS_* environment variables
.\Invoke-ClientOverviewExample.ps1 -ApiKey (Read-Host -AsSecureString) -ClientName 'Celerium' -Verbose

.\Get-MyITProcessClientsReport\Get-MyITProcessClientsReport.ps1 -ApiKey '12345' -Report All -ShowReport
```

Help info and a list of parameters can be found by running `Get-Help <script>`, such as:

```posh
Get-Help .\Get-MyITProcessUsersReport\Get-MyITProcessUsersReport.ps1 -Full
```

:warning: Please note that the following examples are provided **"AS IS"** and only serve as a proof of concept to show possible uses of the [Celerium.MyITProcess](https://github.com/Celerium/Celerium.MyITProcess) PowerShell wrapper

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>

---

## Client Reports

![Client Reports](https://raw.githubusercontent.com/Celerium/Celerium.MyITProcess/main/.github/images/Celerium_MyITProcessClientsReport.png)

## Review Reports

![Review Reports](https://raw.githubusercontent.com/Celerium/Celerium.MyITProcess/main/.github/images/Celerium_MyITProcessReviewsReport.png)

## User Reports

![User Reports](https://raw.githubusercontent.com/Celerium/Celerium.MyITProcess/main/.github/images/Celerium_MyITProcessUsersReport.png)
