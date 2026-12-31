Describe "Certificate cleanup" {
    BeforeAll {
        $bundlePath = "/etc/ssl/cert.pem"
        if ($env:CERTIFICATE_BUNDLE_PATH) {
            $bundlePath = $env:CERTIFICATE_BUNDLE_PATH
        }

        # Every eMudhra `emSign` root and `AAA Certificate Services`, the roots that
        # macOS 27.2.1, 26.7.3 and 15.8.3 remove, and that the VMs remove again at startup
        $blockedRootPattern = "^(emSign |AAA Certificate Services$)"
        $nameType = [System.Security.Cryptography.X509Certificates.X509NameType]::SimpleName
        $certificates = [System.Security.Cryptography.X509Certificates.X509Certificate2Collection]::new()
        $certificates.ImportFromPem((Get-Content -LiteralPath $bundlePath -Raw -ErrorAction Stop))
        $certificateNames = @($certificates | ForEach-Object { $_.GetNameInfo($nameType, $false) })

        $originalCertificates = [System.Security.Cryptography.X509Certificates.X509Certificate2Collection]::new()
        $originalCertificates.ImportFromPem((Get-Content -LiteralPath "$bundlePath.orig" -Raw -ErrorAction Stop))
        $expectedThumbprints = @($originalCertificates | Where-Object {
            $_.GetNameInfo($nameType, $false) -notmatch $blockedRootPattern
        } | ForEach-Object { $_.Thumbprint })
    }

    AfterAll {
        foreach ($certificate in $certificates) {
            $certificate.Dispose()
        }
        foreach ($certificate in $originalCertificates) {
            $certificate.Dispose()
        }
    }

    It "Blocked root CA certificates are removed" {
        $certificateNames -match $blockedRootPattern | Should -BeNullOrEmpty
    }

    It "All other certificates are preserved" {
        $expectedThumbprints.Count | Should -BeGreaterThan 0
        Compare-Object -ReferenceObject $expectedThumbprints -DifferenceObject @($certificates.Thumbprint) |
            Should -BeNullOrEmpty
    }
}

Describe "Homebrew ca-certificates" {
    It "Bundle does not mention eMudhra or emSign" {
        $bundlePath = "$(brew --prefix ca-certificates)/share/ca-certificates/cacert.pem"
        $bundlePath | Should -Exist

        # Text search, like grep: it matches the bundle's text labels, not the certificates themselves
        Select-String -LiteralPath $bundlePath -Pattern "eMudhra|emSign" | ForEach-Object Line |
            Should -BeNullOrEmpty -Because "$(brew list --versions ca-certificates) must not contain eMudhra roots"
    }
}
