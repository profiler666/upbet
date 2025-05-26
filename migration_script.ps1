# Create new directory structure
$directories = @(
    # Core directories
    "lib/core/config",
    "lib/core/di",
    "lib/core/presentation/navigation",
    "lib/core/presentation/widgets",
    "lib/core/theme",
    "lib/core/utils",
    "lib/core/services/firebase",
    "lib/core/services/auth",
    "lib/core/services/storage",
    
    # Feature directories
    "lib/features/place_bet/models",
    "lib/features/place_bet/providers",
    "lib/features/place_bet/screens",
    "lib/features/place_bet/widgets",
    
    "lib/features/track_progress/models",
    "lib/features/track_progress/providers",
    "lib/features/track_progress/screens",
    "lib/features/track_progress/widgets",
    
    "lib/features/contribute/models",
    "lib/features/contribute/providers",
    "lib/features/contribute/screens",
    "lib/features/contribute/widgets",
    
    "lib/features/browse_feed/models",
    "lib/features/browse_feed/providers",
    "lib/features/browse_feed/screens",
    "lib/features/browse_feed/widgets",
    
    "lib/features/sign_in/models",
    "lib/features/sign_in/providers",
    "lib/features/sign_in/screens",
    "lib/features/sign_in/widgets"
)

# Create each directory if it doesn't exist
foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force
        Write-Host "Created directory: $dir"
    }
}

Write-Host "Directory structure created successfully!" 