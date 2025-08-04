# HandBrakeKit Framework - Build & Integration Guide

> **HandBrakeKit** is a standalone macOS framework that provides the core HandBrake video encoding functionality for integration into other applications.

## Table of Contents
- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Building HandBrakeKit](#building-handbrakekit)
- [Framework Structure](#framework-structure)
- [Integration Guide](#integration-guide)
- [Usage Examples](#usage-examples)
- [Troubleshooting](#troubleshooting)
- [Advanced Configuration](#advanced-configuration)

---

## Overview

HandBrakeKit encapsulates the powerful HandBrake video transcoding engine into a reusable macOS framework. It provides:

- **Complete video encoding pipeline** (input → processing → output)
- **Multiple codec support** (H.264, H.265, VP9, AV1, etc.)
- **Audio processing** (AAC, MP3, FLAC, Opus, etc.)
- **Video filtering** (deinterlacing, denoising, scaling, cropping)
- **Subtitle handling** (SRT, SSA, VobSub, etc.)
- **Built-in presets** for common encoding scenarios
- **Progress tracking** and error handling

**Framework Details:**
- **Target Platform:** macOS 10.13+
- **Architectures:** ARM64 (Apple Silicon), x86_64 (Intel)
- **Size:** ~41MB (includes all dependencies)
- **Language:** Objective-C with C/C++ core
- **Bundle ID:** `fr.handbrake.HandBrakeKit`

---

## Prerequisites

### System Requirements
- **macOS:** 10.13 (High Sierra) or later
- **Xcode:** 16.0+ with Command Line Tools
- **Architecture:** Apple Silicon (ARM64) or Intel (x86_64)
- **Disk Space:** ~2GB for build artifacts

### Required Tools
```bash
# Verify Xcode installation
xcode-select --print-path
# Should output: /Applications/Xcode.app/Contents/Developer

# Verify command line tools
xcodebuild -version
# Should output Xcode version info

# Check available targets
which make && which python3
```

### Development Dependencies
The build system will automatically download and compile these dependencies:
- **FFmpeg** (video/audio codecs)
- **x264, x265** (H.264/H.265 encoders)
- **SVT-AV1** (AV1 encoder)
- **libvpx** (VP8/VP9 support)
- **LAME, Opus, Vorbis** (audio encoders)
- **FreeType, HarfBuzz** (subtitle rendering)
- **And 20+ other libraries**

---

## Building HandBrakeKit

### Step 1: Clone HandBrake Source
```bash
# Clone the HandBrake repository
git clone https://github.com/HandBrake/HandBrake.git
cd HandBrake

# Optional: Check out specific version
git checkout 1.7.3  # or desired version tag
```

### Step 2: Build External Dependencies
The HandBrakeKit framework depends on libhb (HandBrake core library) and numerous contrib libraries. These must be built first.

```bash
# Build all external dependencies (libhb + contrib libraries)
xcodebuild -project macosx/HandBrake.xcodeproj \
           -target external \
           -configuration release

# This will:
# - Download all required source packages
# - Compile libhb and all contrib dependencies  
# - Install them to build/release/external/
# - Take 10-30 minutes depending on your machine
```

**What this builds:**
- `build/release/external/libhb/` - HandBrake core library
- `build/release/external/contrib/lib/` - All codec libraries
- `build/release/external/contrib/include/` - Header files

### Step 3: Build HandBrakeKit Framework
```bash
# Build the HandBrakeKit framework
xcodebuild -project macosx/HandBrake.xcodeproj \
           -target HandBrakeKit \
           -configuration release

# This will:
# - Compile all HandBrakeKit Objective-C sources
# - Link with libhb and contrib libraries
# - Create the complete framework bundle
# - Generate debug symbols (.dSYM)
# - Take 1-3 minutes
```

### Step 4: Verify Build Success
```bash
# Check that framework was created
ls -la macosx/build/release/HandBrakeKit.framework/

# Verify framework binary
file macosx/build/release/HandBrakeKit.framework/Versions/A/HandBrakeKit
# Should show: Mach-O 64-bit dynamically linked shared library arm64

# Check framework size
du -sh macosx/build/release/HandBrakeKit.framework/
# Should show: ~41MB total
```

### Alternative: Build Both Steps Together
```bash
# Build external dependencies AND framework in one command
xcodebuild -project macosx/HandBrake.xcodeproj \
           -target HandBrakeKit \
           -configuration release
# Xcode will automatically build dependencies first
```

### Build Configurations
- **release** - Optimized for distribution (recommended)
- **debug** - Includes debug symbols and logging
- **release-sandbox** - Sandboxed release build
- **debug-sandbox** - Sandboxed debug build

---

## Framework Structure

### Directory Layout
```
HandBrakeKit.framework/
├── HandBrakeKit                    # Main framework binary (41MB)
├── Headers/                        # Public API headers (32 files)
│   ├── HandBrakeKit.h             # Main framework header
│   ├── HBCore.h                   # Core engine interface
│   ├── HBJob.h                    # Encoding job management
│   ├── HBTitle.h                  # Source media analysis
│   ├── HBVideo.h, HBAudio.h       # Media track configuration
│   ├── HBFilters.h, HBPicture.h   # Video processing
│   ├── HBPresetsManager.h         # Built-in presets
│   └── HB*.h                      # Additional APIs
├── Modules/                        # Module map for Swift/Obj-C
├── PrivateHeaders/                 # Internal implementation headers
├── Resources/                      # Framework resources & Info.plist
└── Versions/A/ → (same as above)   # Versioned framework structure
```

### Debug Symbols
```
HandBrakeKit.framework.dSYM/        # Debug symbols for crash analysis
└── Contents/Resources/DWARF/HandBrakeKit
```

### Key API Classes

| Class | Purpose |
|-------|---------|
| `HBCore` | Main HandBrake engine, scanning, encoding control |
| `HBJob` | Represents an encoding job with all settings |
| `HBTitle` | Source media file with track information |
| `HBVideo` | Video encoding settings (codec, quality, etc.) |
| `HBAudio` | Audio track collection and encoding settings |
| `HBSubtitles` | Subtitle track management |
| `HBFilters` | Video filters (deinterlace, denoise, etc.) |
| `HBPicture` | Picture settings (crop, scale, rotate) |
| `HBRange` | Chapter/time range selection |
| `HBPresetsManager` | Access to built-in encoding presets |
| `HBUtilities` | Helper functions and formatters |

---

## Integration Guide

### Step 1: Add Framework to Your Project

#### Option A: Manual Integration
1. **Copy framework** to your project directory:
   ```bash
   cp -R HandBrakeKit.framework /path/to/YourProject/Frameworks/
   ```

2. **Add to Xcode:**
   - Open your Xcode project
   - Drag `HandBrakeKit.framework` into your project
   - Choose "Copy items if needed"
   - Add to your target

3. **Configure Build Settings:**
   - Target → Build Settings → Framework Search Paths
   - Add: `$(PROJECT_DIR)/Frameworks`

#### Option B: Embedded Framework
1. **Add framework** to project (as above)
2. **Target → Build Phases → New Copy Files Phase**
3. **Destination:** "Frameworks"
4. **Add** HandBrakeKit.framework
5. **Check** "Code Sign On Copy"

### Step 2: Import and Initialize

#### Objective-C
```objective-c
#import <HandBrakeKit/HandBrakeKit.h>

@interface ViewController : NSViewController <HBCoreDelegate>
@property (nonatomic, strong) HBCore *core;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    // Initialize HandBrake core
    self.core = [[HBCore alloc] initWithLogLevel:1 name:@"MyApp"];
    self.core.delegate = self;
}

@end
```

#### Swift
```swift
import HandBrakeKit

class ViewController: NSViewController, HBCoreDelegate {
    private var core: HBCore?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Initialize HandBrake core
        core = HBCore(logLevel: 1, name: "MyApp")
        core?.delegate = self
    }
}
```

### Step 3: Configure Build Settings

#### Required Linker Flags
Add to **Other Linker Flags** (`OTHER_LDFLAGS`):
```
-framework HandBrakeKit
-framework IOSurface
-framework CoreMedia
-framework VideoToolbox
-framework AudioToolbox
-framework Metal
-lc++
-liconv
-lz
-lbz2
```

#### Runtime Requirements
- **macOS Deployment Target:** 10.13 minimum
- **Code Signing:** Required for distribution
- **Hardened Runtime:** Compatible
- **App Sandbox:** Requires proper entitlements

### Step 4: Required Entitlements (for Sandboxed Apps)
```xml
<!-- com.YourApp.entitlements -->
<key>com.apple.security.device.usb</key>
<true/>
<key>com.apple.security.device.dvd</key>
<true/>
<key>com.apple.security.files.user-selected.read-write</key>
<true/>
<key>com.apple.security.temporary-exception.files.absolute-path.read-write</key>
<array>
    <string>/tmp/</string>
</array>
```

---

## Usage Examples

### Basic Video Encoding

```objective-c
#import <HandBrakeKit/HandBrakeKit.h>

@interface VideoEncoder : NSObject <HBCoreDelegate>
@property (nonatomic, strong) HBCore *core;
@property (nonatomic, strong) HBJob *currentJob;
@end

@implementation VideoEncoder

- (void)encodeVideo:(NSURL *)inputURL toOutput:(NSURL *)outputURL {
    // 1. Initialize core
    self.core = [[HBCore alloc] initWithLogLevel:1 name:@"VideoEncoder"];
    self.core.delegate = self;
    
    // 2. Scan source file
    [self.core scanURL:inputURL 
               titleIndex:0 
                 previews:10 
              minDuration:10 
           progressHandler:^(HBState state, HBProgress progress, NSString *info) {
               NSLog(@"Scanning: %@", info);
           } 
         completionHandler:^(HBCoreResult result) {
             if (result == HBCoreResultDone) {
                 [self setupEncodingJob:outputURL];
             }
         }];
}

- (void)setupEncodingJob:(NSURL *)outputURL {
    // 3. Get first title
    HBTitle *title = self.core.titles.firstObject;
    if (!title) {
        NSLog(@"No titles found");
        return;
    }
    
    // 4. Create encoding job
    self.currentJob = [[HBJob alloc] initWithTitle:title andPreset:[HBPresetsManager.defaultManager.defaultPreset copy]];
    self.currentJob.outputURL = outputURL;
    
    // 5. Configure video settings
    self.currentJob.video.encoder = HBVideoEncoderX264;
    self.currentJob.video.qualityType = HBVideoQualityTypeConstantQuality;
    self.currentJob.video.quality = 20.0; // RF 20
    
    // 6. Start encoding
    [self.core encodeJob:self.currentJob 
         progressHandler:^(HBState state, HBProgress progress, NSString *info) {
             NSLog(@"Encoding: %.1f%% - %@", progress.percent, info);
         } 
       completionHandler:^(HBCoreResult result) {
             if (result == HBCoreResultDone) {
                 NSLog(@"Encoding completed successfully!");
             } else {
                 NSLog(@"Encoding failed: %ld", (long)result);
             }
         }];
}

#pragma mark - HBCoreDelegate

- (void)core:(HBCore *)core updatedState:(HBState)state {
    NSLog(@"Core state changed: %ld", (long)state);
}

@end
```

### Using Built-in Presets

```objective-c
// Get available presets
HBPresetsManager *presetsManager = [HBPresetsManager defaultManager];
NSArray<HBPreset *> *presets = presetsManager.root.children;

// Find specific preset
HBPreset *h264Preset = nil;
for (HBPreset *preset in presets) {
    if ([preset.name containsString:@"H.264"]) {
        h264Preset = preset;
        break;
    }
}

// Apply preset to job
if (h264Preset) {
    [self.currentJob applyPreset:h264Preset];
}
```

### Swift Example

```swift
import HandBrakeKit

class VideoEncoder: NSObject, HBCoreDelegate {
    private var core: HBCore?
    private var currentJob: HBJob?
    
    func encodeVideo(input: URL, output: URL) {
        // Initialize core
        core = HBCore(logLevel: 1, name: "SwiftEncoder")
        core?.delegate = self
        
        // Scan source
        core?.scan(input, titleIndex: 0, previews: 10, minDuration: 10,
                   progressHandler: { state, progress, info in
                       print("Scanning: \(info ?? "")")
                   },
                   completionHandler: { [weak self] result in
                       if result == .done {
                           self?.setupJob(output: output)
                       }
                   })
    }
    
    private func setupJob(output: URL) {
        guard let title = core?.titles.first,
              let preset = HBPresetsManager.default.defaultPreset.copy() as? HBPreset else {
            return
        }
        
        // Create job
        currentJob = HBJob(title: title, andPreset: preset)
        currentJob?.outputURL = output
        
        // Configure settings
        currentJob?.video.encoder = .x264
        currentJob?.video.qualityType = .constantQuality
        currentJob?.video.quality = 20.0
        
        // Start encoding
        core?.encode(currentJob!,
                     progressHandler: { state, progress, info in
                         print("Encoding: \(progress.percent)% - \(info ?? "")")
                     },
                     completionHandler: { result in
                         print("Encoding \(result == .done ? "completed" : "failed")")
                     })
    }
    
    // MARK: - HBCoreDelegate
    
    func core(_ core: HBCore, updatedState state: HBState) {
        print("State: \(state.rawValue)")
    }
}
```

### Advanced Configuration

```objective-c
// Custom video settings
self.currentJob.video.encoder = HBVideoEncoderX265;
self.currentJob.video.preset = @"medium";
self.currentJob.video.profile = @"main";
self.currentJob.video.level = @"4.0";
self.currentJob.video.maxWidth = 1920;
self.currentJob.video.maxHeight = 1080;

// Audio configuration
HBAudioTrack *audioTrack = self.currentJob.audio.tracks.firstObject;
if (audioTrack) {
    audioTrack.encoder = HBAudioEncoderCAAac;
    audioTrack.bitRate = 128;
    audioTrack.sampleRate = 48000;
}

// Video filters
self.currentJob.filters.deinterlace = HBFiltersDeinterlaceDecomb;
self.currentJob.filters.denoise = HBFiltersDenoiseNLMeans;
self.currentJob.filters.denoisePreset = @"medium";

// Picture settings
self.currentJob.picture.cropTop = 0;
self.currentJob.picture.cropBottom = 0;
self.currentJob.picture.cropLeft = 0;
self.currentJob.picture.cropRight = 0;
```

---

## Troubleshooting

### Build Issues

#### "No such file or directory" during external build
```bash
# Clean and rebuild external dependencies
xcodebuild -project macosx/HandBrake.xcodeproj -target external clean
xcodebuild -project macosx/HandBrake.xcodeproj -target external -configuration release
```

#### "Library not found" errors
- Verify external dependencies built successfully
- Check `build/release/external/lib/` contains `.a` files
- Ensure `EXTERNAL_BUILD` path is correct in Xcode project

#### "Permission denied" during build
```bash
# Check write permissions
chmod -R u+w macosx/build/

# Clean Xcode cache
rm -rf ~/Library/Developer/Xcode/DerivedData/HandBrake-*
```

### Framework Integration Issues

#### "Framework not found HandBrakeKit"
- Verify framework is in correct path
- Check Framework Search Paths in Build Settings
- Ensure framework is added to target

#### "Symbol not found" at runtime
- Add required system frameworks to Link Binary With Libraries
- Check that all required linker flags are set
- Verify framework architecture matches target architecture

#### Code signing issues
- Framework must be code signed for distribution
- Enable "Code Sign On Copy" in Copy Files phase
- Match development team between app and framework

### Runtime Issues

#### "dyld: Library not loaded"
- Framework not properly embedded in app bundle
- Missing required system frameworks
- Architecture mismatch (ARM64 vs x86_64)

#### Crashes during encoding
- Check file permissions for input/output files
- Verify sufficient disk space for output
- Enable debug logging to identify issues:
  ```objective-c
  HBCore *core = [[HBCore alloc] initWithLogLevel:3 name:@"Debug"];
  ```

#### Poor encoding performance
- Check Activity Monitor for CPU/memory usage
- Consider reducing encoding preset (faster settings)
- Verify hardware acceleration is working:
  ```objective-c
  // Check available encoders
  NSArray *encoders = [HBCore encoders];
  for (NSDictionary *encoder in encoders) {
      NSLog(@"%@", encoder);
  }
  ```

---

## Advanced Configuration

### Custom Build Options

#### Building for specific architectures
```bash
# ARM64 only (Apple Silicon)
xcodebuild -project macosx/HandBrake.xcodeproj \
           -target HandBrakeKit \
           -configuration release \
           ARCHS=arm64

# x86_64 only (Intel)
xcodebuild -project macosx/HandBrake.xcodeproj \
           -target HandBrakeKit \
           -configuration release \
           ARCHS=x86_64

# Universal Binary (both architectures)
xcodebuild -project macosx/HandBrake.xcodeproj \
           -target HandBrakeKit \
           -configuration release \
           ARCHS="arm64 x86_64"
```

#### Custom installation path
```bash
# Install to custom location
xcodebuild -project macosx/HandBrake.xcodeproj \
           -target HandBrakeKit \
           -configuration release \
           INSTALL_PATH="/path/to/custom/frameworks" \
           install
```

### Framework Variants

#### Minimal framework (smaller size)
You can create a minimal framework by modifying the build settings to exclude certain codecs:

```bash
# Disable optional features to reduce size
xcodebuild -project macosx/HandBrake.xcodeproj \
           -target HandBrakeKit \
           -configuration release \
           FEATURE_QSV=0 \
           FEATURE_NVENC=0 \
           FEATURE_VCE=0
```

#### Static library variant
For apps that prefer static linking:

```bash
# Build static library instead of framework
xcodebuild -project macosx/HandBrake.xcodeproj \
           -target external \
           -configuration release

# The static library will be at:
# build/release/external/libhb/libhandbrake.a
```

### Distribution

#### Creating installer package
```bash
# Create distribution package
productbuild --component HandBrakeKit.framework \
             /Library/Frameworks \
             HandBrakeKit-Installer.pkg
```

#### Code signing for distribution
```bash
# Sign framework
codesign --force --verify --verbose --sign "Developer ID Application: Your Name" HandBrakeKit.framework

# Verify signature
codesign --verify --verbose HandBrakeKit.framework
spctl --assess --type execute HandBrakeKit.framework
```

---

## License & Attribution

HandBrakeKit is based on HandBrake, which is licensed under the **GNU General Public License (GPL) Version 2**.

**Important:** Any application that integrates HandBrakeKit **must also be licensed under GPL v2** or a compatible license, as required by the GPL.

For commercial licensing options, contact the HandBrake team.

### Credits
- **HandBrake Team** - Core video encoding engine
- **FFmpeg Project** - Media codec libraries  
- **VideoLAN** - x264/x265 encoders
- **And many other open source contributors**

---

## Support & Resources

- **HandBrake Documentation:** https://handbrake.fr/docs/
- **Source Code:** https://github.com/HandBrake/HandBrake
- **Community Forum:** https://forum.handbrake.fr/
- **Bug Reports:** https://github.com/HandBrake/HandBrake/issues

---

**Happy encoding! 🎬**