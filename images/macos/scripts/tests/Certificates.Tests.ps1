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

# https://github.com/actions/runner-images/issues/15191
Describe "Homebrew ca-certificates" {
    BeforeAll {
        $homebrewBundlePath = "$(brew --prefix)/etc/ca-certificates/cert.pem"
        $homebrewBlockedRootNames = @(
            "emSign ECC Root CA - G3"
            "AAA Certificate Services"
        )
    }

    It "Bundle exists and is not empty" {
        $homebrewBundlePath | Should -Exist
        (Get-Item -LiteralPath $homebrewBundlePath).Length | Should -BeGreaterThan 0
    }

    It "Bundle contains a valid current certificate set" {
        $certificates = [System.Security.Cryptography.X509Certificates.X509Certificate2Collection]::new()
        $certificates.ImportFromPem((Get-Content -LiteralPath $homebrewBundlePath -Raw -ErrorAction Stop))
        $certificates.Count | Should -BeGreaterThanOrEqual 50

        $nameType = [System.Security.Cryptography.X509Certificates.X509NameType]::SimpleName
        $certificateNames = @($certificates | ForEach-Object { $_.GetNameInfo($nameType, $false) })
        foreach ($rootName in $homebrewBlockedRootNames) {
            $certificateNames | Should -Not -Contain $rootName
        }

        foreach ($certificate in $certificates) {
            $certificate.Dispose()
        }
    }
}
