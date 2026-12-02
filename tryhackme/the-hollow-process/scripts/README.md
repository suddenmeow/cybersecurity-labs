# General-purpose read-only PowerShell collectors

These examples are generalized reconstructions of three collectors exercised in an authorized lab. They are not the exact exported files, and the parameterized versions have not been runtime-tested on Windows. Use only on systems you are authorized to investigate. Run in Windows PowerShell on the intended analysis endpoint or against an authorized mounted evidence source. They are standalone examples; integrating parameter passing into Kansa may require an adapter. Use literal paths and analyst-selected registry keys. No executable is launched and no registry values are written.

```powershell
.\Get-SuspiciousBinary.ps1 -Path 'C:\Evidence\sample.exe'
.\Get-BinaryComparison.ps1 -SuspiciousPath 'C:\Evidence\sample.exe' -ReferencePaths @('C:\Evidence\reference.exe')
.\Get-RegistryStartup.ps1 -Paths @('HKLM:\SOFTWARE\Example')
```

Results are structured objects. Export them to a separate case output directory as needed. Missing paths are skipped by the comparison and registry examples; incomplete output must be documented. A valid signature does not establish safe behavior. Hash matches identify identical file contents, not process-memory integrity. Registry value collection may reveal sensitive configuration; handle output appropriately.
