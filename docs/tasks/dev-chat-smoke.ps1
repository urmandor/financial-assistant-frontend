$ErrorActionPreference = 'Stop'

if (-not ('DevChatSmoke.CredentialStore' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Net;
using System.Runtime.InteropServices;

namespace DevChatSmoke {
    public static class CredentialStore {
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        private struct Credential {
            public uint Flags;
            public uint Type;
            public string TargetName;
            public string Comment;
            public System.Runtime.InteropServices.ComTypes.FILETIME LastWritten;
            public uint BlobSize;
            public IntPtr Blob;
            public uint Persist;
            public uint AttributeCount;
            public IntPtr Attributes;
            public string TargetAlias;
            public string UserName;
        }

        [DllImport("advapi32.dll", EntryPoint = "CredReadW",
            CharSet = CharSet.Unicode, SetLastError = true)]
        [return: MarshalAs(UnmanagedType.Bool)]
        private static extern bool Read(string target, uint type, uint flags, out IntPtr pointer);

        [DllImport("advapi32.dll", EntryPoint = "CredFree")]
        private static extern void Free(IntPtr pointer);

        public static NetworkCredential Get(string target) {
            IntPtr pointer;
            const uint GenericCredential = 1;
            if (!Read(target, GenericCredential, 0, out pointer)) {
                throw new Win32Exception(Marshal.GetLastWin32Error());
            }

            try {
                var value = (Credential)Marshal.PtrToStructure(pointer, typeof(Credential));
                return new NetworkCredential(value.UserName,
                    Marshal.PtrToStringUni(value.Blob, checked((int)value.BlobSize / 2)));
            } finally {
                Free(pointer);
            }
        }
    }
}
'@
}

$baseUrl = 'https://financial-assistant-backend-dev.menuvis.workers.dev'
$stage = 'Credential lookup'
try {
    $credential = [DevChatSmoke.CredentialStore]::Get('FinancialAssistantDevSmokeTest')
    $stage = 'Dev sign-in'
    $login = Invoke-RestMethod -Method Post -Uri "$baseUrl/api/auth/login" `
        -ContentType 'application/json' -TimeoutSec 20 `
        -Body (@{ email = $credential.UserName; password = $credential.Password } | ConvertTo-Json -Compress)
    if ($login.token -isnot [string] -or [string]::IsNullOrWhiteSpace($login.token)) {
        Write-Error 'Dev sign-in did not return a token.' -ErrorAction Continue
        exit 1
    }
    Write-Output 'Dev sign-in returned a token.'

    $stage = 'Dev chat'
    $response = Invoke-WebRequest -UseBasicParsing -Method Post -Uri "$baseUrl/api/chat" `
        -ContentType 'application/json' -TimeoutSec 95 `
        -Headers @{ Authorization = "Bearer $($login.token)" } `
        -Body '{"message":"Hi","history":[]}'
    $reply = ($response.Content | ConvertFrom-Json).reply
    if ($response.StatusCode -ne 200 -or $reply -isnot [string] -or [string]::IsNullOrWhiteSpace($reply)) {
        Write-Error 'Expected HTTP 200 with a non-empty JSON reply.' -ErrorAction Continue
        exit 1
    }
    Write-Output 'Dev chat returned HTTP 200 with a non-empty JSON reply.'
} catch {
    $status = $_.Exception.Response.StatusCode
    if ($null -ne $status) {
        Write-Error "$stage failed with HTTP $([int]$status)." -ErrorAction Continue
    } else {
        Write-Error "$stage failed before a usable HTTP response was available." -ErrorAction Continue
    }
    exit 1
}
