# <copyright file="Get-DotNetTool.Tests.ps1" company="Endjin Limited">
# Copyright (c) Endjin Limited. All rights reserved.
# </copyright>

BeforeAll {
    # sut
    . $PSCommandPath.Replace('.Tests.ps1','.ps1')
}

Describe 'Get-DotNetTool' {
    
    Context 'Listing tools' {
        It 'should throw when dotnet fails without producing output' {
            Mock _runDotNetToolList {}
            $LASTEXITCODE = 7

            { Get-DotNetTool -Name 'someglobal.tool' -Global } |
                Should -Throw "*dotnet tool list*exit code (7)*"
        }

        It 'should reject partial results from a failed command' {
            Mock _runDotNetToolList { 'Package Id  Version  Commands', '---', 'some.tool  1.0.0  some' }
            $LASTEXITCODE = 42

            { Get-DotNetTool -Name 'some.tool' -Local } |
                Should -Throw "*dotnet tool list*exit code (42)*"
        }

        It 'should return a matching tool when the command succeeds' {
            Mock _runDotNetToolList { 'Package Id  Version  Commands', '---', 'some.tool  1.0.0  some' }
            $LASTEXITCODE = 0

            $result = Get-DotNetTool -Name 'some.tool' -Local

            $result.version | Should -Be '1.0.0'
        }
    }

    Context 'No global tools installed' {
        BeforeAll {
            Mock _runDotNetToolList { @'
Package Id      Version      Commands      Manifest
--------------------------------------------------- 
'@
}
        }

        It 'should execute successfully and return nothing' {
            $LASTEXITCODE = 0
            $result = Get-DotNetTool -Name 'someglobal.tool' -Global

            Assert-MockCalled _runDotNetToolList -Exactly 1
            $result | Should -BeNullOrEmpty
        }
    }
    
}