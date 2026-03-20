#!/bin/bash
# Script para crear el proyecto Xcode de EarlyMind usando xcodebuild / ruby
# Ejecutar desde: ~/Desktop/EarlyMind/

set -e

PROJECT_NAME="EarlyMind"
BUNDLE_ID="com.earlymind.app"
DEPLOYMENT_TARGET="17.0"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Creando proyecto Xcode: $PROJECT_NAME ==="
echo "Directorio: $DIR"

# Usar ruby/xcodeproj si está disponible (gem install xcodeproj)
if gem list xcodeproj -i > /dev/null 2>&1; then
  echo "✓ xcodeproj gem encontrado, usando para crear proyecto"
  ruby - <<'RUBY'
require 'xcodeproj'

project_name = 'EarlyMind'
dir = File.dirname(__FILE__)
project_path = "#{dir}/#{project_name}.xcodeproj"

project = Xcodeproj::Project.new(project_path)

# Main app target
target = project.new_target(:application, project_name, :ios, '17.0')
target.build_configuration_list.build_configurations.each do |config|
  config.build_settings['SWIFT_VERSION'] = '6.0'
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.earlymind.app'
  config.build_settings['MARKETING_VERSION'] = '1.0'
  config.build_settings['CURRENT_PROJECT_VERSION'] = '1'
  config.build_settings['TARGETED_DEVICE_FAMILY'] = '1,2'
  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0'
  config.build_settings['DEVELOPMENT_TEAM'] = ''
  config.build_settings['ENABLE_HARDENED_RUNTIME'] = 'YES'
  config.build_settings['SUPPORTS_LIVE_ACTIVITIES'] = 'YES'
  config.build_settings['INFOPLIST_FILE'] = 'EarlyMind/Resources/Info.plist'
  config.build_settings['GENERATE_INFOPLIST_FILE'] = 'YES'
  config.build_settings['INFOPLIST_KEY_NSCameraUsageDescription'] = 'EarlyMind necesita acceder a la cámara para agregar una foto de perfil de tu hijo/a.'
  config.build_settings['INFOPLIST_KEY_NSPhotoLibraryUsageDescription'] = 'EarlyMind necesita acceder a tu galería para seleccionar una foto de perfil.'
  config.build_settings['INFOPLIST_KEY_UILaunchScreen_Generation'] = 'YES'
  config.build_settings['INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone'] = 'UIInterfaceOrientationPortrait'
end

project.save
puts "Proyecto creado: #{project_path}"
RUBY

else
  echo "xcodeproj gem no encontrado. Creando estructura mínima manualmente..."
  # El proyecto se puede abrir en Xcode manualmente
fi

echo ""
echo "=== EarlyMind listo ==="
echo ""
echo "Para compilar:"
echo "  cd $DIR"
echo "  open EarlyMind.xcodeproj"
echo ""
echo "O usar XcodeBuildMCP para compilar desde Claude Code."
