param(
    [string]$Build = "",    # Debug | Release | empty
    [string]$Arch = ""      # x86 | x64 | empty
)

$ConanRoot = "conan"

function Install-Conan {
    param(
        [string]$Build,
        [string]$Arch
    )

    Write-Host "Installing $Build $Arch..." -ForegroundColor Cyan

    conan install . `
        -s os=Windows `
        -s arch=$Arch `
        -s build_type=$Build `
        --output-folder=$ConanRoot/$Build `
        --build=never

    if ($LASTEXITCODE -ne 0) {
        Write-Host "Conan install failed for $Build $Arch" -ForegroundColor Red
        exit 1
    }

    Write-Host "Conan install completed for $Build $Arch" -ForegroundColor Green
}


# -----------------------------------------------------------------------------
# Validation
# -----------------------------------------------------------------------------

if (-not [string]::IsNullOrEmpty($Build)) {
    if ($Build -ne "Debug" -and $Build -ne "Release") {
        Write-Host "Invalid -Build value. (-Build Debug | Release | empty)" -ForegroundColor Red
        exit 1
    }
}
if (-not [string]::IsNullOrEmpty($Arch)) {
    if ($Arch -ne "x86" -and $Arch -ne "x64") {
        Write-Host "Invalid -Arch value. (-Arch x86 | x64 | empty)" -ForegroundColor Red
        exit 1
    }
}

if ([string]::IsNullOrEmpty($Arch)) {
    $Arch = "x86"
}


# -------------------------------------------------------------------
# Install logic
# -------------------------------------------------------------------

if ([string]::IsNullOrEmpty($Build)) {

    if (Test-Path $ConanRoot) {
        Write-Host "Removing existing Conan output folder '$ConanRoot'..." -ForegroundColor Yellow
        Remove-Item -Recurse -Force $ConanRoot
    }

    Install-Conan -Build "Debug"   -Arch $Arch
    Install-Conan -Build "Release" -Arch $Arch
}
else {

    $ConanFolder = "$ConanRoot\$Build"

    if (Test-Path $ConanFolder) {
        Write-Host "Removing existing Conan output folder '$ConanFolder'..." -ForegroundColor Yellow
        Remove-Item -Recurse -Force $ConanFolder
    }

    Install-Conan -Build $Build -Arch $Arch
}

Write-Host "Conan dependencies installed successfully!" -ForegroundColor Green
