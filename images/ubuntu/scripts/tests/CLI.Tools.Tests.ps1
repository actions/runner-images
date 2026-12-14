Describe "Azure CLI" -Skip:(-not (Test-ToolsetModuleEnabled "azure-cli")) {
    It "Azure CLI" {
        "az --version" | Should -ReturnZeroExitCode
    }
}

Describe "Azure DevOps CLI" -Skip:(-not (Test-ToolsetModuleEnabled "azure-devops-cli")) {
    It "az devops" {
        "az devops -h" | Should -ReturnZeroExitCode
    }
}

Describe "Aliyun CLI" -Skip:((-not (Test-IsUbuntu22-X64)) -or -not (Test-ToolsetModuleEnabled "aliyun-cli")) {
    It "Aliyun CLI" {
        "aliyun version" | Should -ReturnZeroExitCode
    }
}

Describe "AWS" -Skip:(-not (Test-ToolsetModuleEnabled "aws-tools")) {
    It "AWS CLI" {
        "aws --version" | Should -ReturnZeroExitCode
    }

    It "Session Manager Plugin for the AWS CLI" {
        session-manager-plugin 2>&1 | Out-String | Should -Match "plugin was installed successfully"
    }

    It "AWS SAM CLI" {
        "sam --version" | Should -ReturnZeroExitCode
    }
}

Describe "GitHub CLI" -Skip:(-not (Test-ToolsetModuleEnabled "github-cli")) {
    It "gh cli" {
        "gh --version" | Should -ReturnZeroExitCode
    }
}

Describe "Google Cloud CLI" -Skip:(-not (Test-ToolsetModuleEnabled "google-cloud-cli")) {
    It "Google Cloud CLI" {
        "gcloud --version" | Should -ReturnZeroExitCode
    }
}

Describe "OC CLI" -Skip:((-not (Test-IsUbuntu22)) -or -not (Test-ToolsetModuleEnabled "oc-cli")) {
    It "OC CLI" {
        "oc version" | Should -ReturnZeroExitCode
    }
}

Describe "Oras CLI" -Skip:((-not (Test-IsUbuntu22-X64)) -or -not (Test-ToolsetModuleEnabled "oras-cli")) {
    It "Oras CLI" {
        "oras version" | Should -ReturnZeroExitCode
    }
}
