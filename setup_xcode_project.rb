#!/usr/bin/env ruby
# setup_xcode_project.rb
# Configura el proyecto Xcode de EarlyMind con todos los archivos Swift,
# grupos de carpetas, targets y configuraciones de build.

require 'xcodeproj'

DIR = File.dirname(__FILE__)
PROJECT_PATH = "#{DIR}/EarlyMind.xcodeproj"

# Cargar el proyecto existente o crear uno nuevo
project = Xcodeproj::Project.open(PROJECT_PATH)

# Limpiar targets existentes
project.targets.each(&:remove_from_project)

# MARK: - Main App Target
app_target = project.new_target(:application, 'EarlyMind', :ios, '17.0')
app_target.build_configuration_list.build_configurations.each do |config|
  is_release = config.name == 'Release'
  config.build_settings.merge!(
    'SWIFT_VERSION'                         => '5.9',
    'PRODUCT_BUNDLE_IDENTIFIER'             => 'com.earlymind.app',
    'PRODUCT_NAME'                          => 'EarlyMind',
    'MARKETING_VERSION'                     => '1.0',
    'CURRENT_PROJECT_VERSION'               => '1',
    'TARGETED_DEVICE_FAMILY'                => '1,2',
    'IPHONEOS_DEPLOYMENT_TARGET'            => '17.0',
    'DEVELOPMENT_TEAM'                      => '',
    'ASSETCATALOG_COMPILER_APPICON_NAME'    => 'AppIcon',
    'ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME' => 'AccentColor',
    'GENERATE_INFOPLIST_FILE'               => 'YES',
    'INFOPLIST_KEY_NSCameraUsageDescription' => 'EarlyMind necesita la cámara para agregar foto de perfil.',
    'INFOPLIST_KEY_NSPhotoLibraryUsageDescription' => 'EarlyMind necesita la galería para seleccionar foto.',
    'INFOPLIST_KEY_UILaunchScreen_Generation' => 'YES',
    'INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone' => 'UIInterfaceOrientationPortrait',
    'INFOPLIST_KEY_UIApplicationSceneManifest_Generation' => 'YES',
    'INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents' => 'YES',
    'SWIFT_EMIT_LOC_STRINGS'                => 'YES',
    'ENABLE_USER_SCRIPT_SANDBOXING'         => 'NO',
    'DEBUG_INFORMATION_FORMAT'              => is_release ? 'dwarf-with-dsym' : 'dwarf',
    'SWIFT_OPTIMIZATION_LEVEL'             => is_release ? '-O' : '-Onone',
    'GCC_PREPROCESSOR_DEFINITIONS'        => is_release ? [] : ['DEBUG=1', '$(inherited)'],
  )
end

# MARK: - Live Activity Extension Target
la_target = project.new_target(:app_extension, 'EarlyMindLiveActivity', :ios, '17.0')
la_target.build_configuration_list.build_configurations.each do |config|
  config.build_settings.merge!(
    'SWIFT_VERSION'              => '5.9',
    'PRODUCT_BUNDLE_IDENTIFIER'  => 'com.earlymind.app.liveactivity',
    'PRODUCT_NAME'               => 'EarlyMindLiveActivity',
    'TARGETED_DEVICE_FAMILY'     => '1,2',
    'IPHONEOS_DEPLOYMENT_TARGET' => '17.0',
    'DEVELOPMENT_TEAM'           => '',
    'GENERATE_INFOPLIST_FILE'    => 'YES',
    'INFOPLIST_KEY_NSExtension'  => {
      'NSExtensionPointIdentifier' => 'com.apple.widgetkit-extension'
    }.to_s,
    'SKIP_INSTALL'               => 'YES',
    'ALWAYS_EMBED_SWIFT_STANDARD_LIBRARIES' => 'NO',
  )
end

# MARK: - Grupos de carpetas

main_group = project.main_group

# Función helper para crear grupo
def find_or_create_group(parent, name, path = nil)
  existing = parent.children.find { |c| c.is_a?(Xcodeproj::Project::Object::PBXGroup) && c.name == name }
  return existing if existing
  group = parent.new_group(name, path)
  group
end

# Grupo principal EarlyMind
em_group = find_or_create_group(main_group, 'EarlyMind', 'EarlyMind')

# Subgrupos
app_group     = find_or_create_group(em_group, 'App', 'App')
features_group = find_or_create_group(em_group, 'Features', 'Features')
core_group    = find_or_create_group(em_group, 'Core', 'Core')
resources_group = find_or_create_group(em_group, 'Resources', 'Resources')

# Features sub-groups
onboarding_group  = find_or_create_group(features_group, 'Onboarding', 'Onboarding')
home_group        = find_or_create_group(features_group, 'Home', 'Home')
screening_group   = find_or_create_group(features_group, 'Screening', 'Screening')
sc_components     = find_or_create_group(screening_group, 'Components', 'Components')
diary_group       = find_or_create_group(features_group, 'Diary', 'Diary')
development_group = find_or_create_group(features_group, 'Development', 'Development')
claude_group      = find_or_create_group(features_group, 'ClaudeTracker', 'ClaudeTracker')
settings_group    = find_or_create_group(features_group, 'Settings', 'Settings')
profile_group     = find_or_create_group(features_group, 'ChildProfile', 'ChildProfile')

# Core sub-groups
models_group    = find_or_create_group(core_group, 'Models', 'Models')
services_group  = find_or_create_group(core_group, 'Services', 'Services')
extensions_group = find_or_create_group(core_group, 'Extensions', 'Extensions')
mascot_group    = find_or_create_group(core_group, 'Mascot', 'Mascot')

# Live Activity group
la_group = find_or_create_group(main_group, 'EarlyMindLiveActivity', 'EarlyMindLiveActivity')

# MARK: - Agregar archivos Swift al proyecto

def add_swift_file(group, path, target)
  ref = group.new_file(path)
  target.source_build_phase.add_file_reference(ref)
  ref
end

# App files
add_swift_file(app_group, 'EarlyMind/App/EarlyMindApp.swift', app_target)
add_swift_file(app_group, 'EarlyMind/App/RootView.swift', app_target)

# Core/Models
add_swift_file(models_group, 'EarlyMind/Core/Models/AppState.swift', app_target)
add_swift_file(models_group, 'EarlyMind/Core/Models/ChildProfile.swift', app_target)
add_swift_file(models_group, 'EarlyMind/Core/Models/MCHATScreening.swift', app_target)
add_swift_file(models_group, 'EarlyMind/Core/Models/DevelopmentMilestone.swift', app_target)

# Core/Services
add_swift_file(services_group, 'EarlyMind/Core/Services/NotificationService.swift', app_target)
add_swift_file(services_group, 'EarlyMind/Core/Services/ClaudeCodeMonitor.swift', app_target)
add_swift_file(services_group, 'EarlyMind/Core/Services/ScreeningStore.swift', app_target)

# Core/Extensions
add_swift_file(extensions_group, 'EarlyMind/Core/Extensions/ColorSystem.swift', app_target)

# Core/Mascot
add_swift_file(mascot_group, 'EarlyMind/Core/Mascot/MochiMascot.swift', app_target)

# Features/Onboarding
add_swift_file(onboarding_group, 'EarlyMind/Features/Onboarding/OnboardingFlowView.swift', app_target)

# Features/Home
add_swift_file(home_group, 'EarlyMind/Features/Home/MainTabView.swift', app_target)
add_swift_file(home_group, 'EarlyMind/Features/Home/HomeView.swift', app_target)

# Features/Screening
add_swift_file(screening_group, 'EarlyMind/Features/Screening/ScreeningView.swift', app_target)
add_swift_file(sc_components, 'EarlyMind/Features/Screening/Components/MCHATFlowView.swift', app_target)

# Features/Diary
add_swift_file(diary_group, 'EarlyMind/Features/Diary/DiaryView.swift', app_target)

# Features/Development
add_swift_file(development_group, 'EarlyMind/Features/Development/DevelopmentView.swift', app_target)

# Features/ClaudeTracker
add_swift_file(claude_group, 'EarlyMind/Features/ClaudeTracker/ClaudeTrackerView.swift', app_target)

# Features/ChildProfile
add_swift_file(profile_group, 'EarlyMind/Features/ChildProfile/CreateChildProfileView.swift', app_target)

# Features/Settings
add_swift_file(settings_group, 'EarlyMind/Features/Settings/SettingsView.swift', app_target)
add_swift_file(settings_group, 'EarlyMind/Features/Settings/ExportView.swift', app_target)

# Live Activity
add_swift_file(la_group, 'EarlyMindLiveActivity/EarlyMindLiveActivityWidget.swift', la_target)

# MARK: - Resources

# Assets
assets_ref = resources_group.new_file('EarlyMind/Resources/Assets.xcassets')
app_target.resources_build_phase.add_file_reference(assets_ref)

# String catalog
strings_ref = resources_group.new_file('EarlyMind/Resources/Localizable.xcstrings')
app_target.resources_build_phase.add_file_reference(strings_ref)

# Privacy manifest
privacy_ref = resources_group.new_file('EarlyMind/Resources/PrivacyInfo.xcprivacy')
app_target.resources_build_phase.add_file_reference(privacy_ref)

# MARK: - Frameworks
frameworks_phase = app_target.frameworks_build_phase
[
  'UIKit.framework',
  'SwiftUI.framework',
  'ActivityKit.framework',
  'UserNotifications.framework',
  'Network.framework',
  'Observation.framework',
].each do |framework|
  file_ref = project.frameworks_group.new_file("System/Library/Frameworks/#{framework}")
  frameworks_phase.add_file_reference(file_ref, true)
end

# MARK: - Embed extension en la app principal
embed_phase = app_target.new_copy_files_build_phase('Embed App Extensions')
embed_phase.dst_subfolder_spec = '13'  # Plug-ins
la_product_ref = la_target.product_reference
file_in_phase = embed_phase.add_file_reference(la_product_ref)
file_in_phase.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }

# Dependency
app_target.add_dependency(la_target)

project.save
puts "✓ Proyecto Xcode configurado correctamente"
puts "  Archivos fuente: #{app_target.source_build_phase.files.count}"
puts "  Extensiones: #{la_target.source_build_phase.files.count}"
puts ""
puts "Abrir en Xcode:"
puts "  open #{PROJECT_PATH}"
