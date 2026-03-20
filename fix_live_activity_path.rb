#!/usr/bin/env ruby
# Corrige la ruta del archivo Live Activity en el proyecto Xcode

require 'xcodeproj'

PROJECT_PATH = File.join(File.dirname(__FILE__), 'EarlyMind.xcodeproj')
project = Xcodeproj::Project.open(PROJECT_PATH)

# Encontrar la referencia del archivo con ruta incorrecta
project.files.each do |file|
  if file.path&.include?('EarlyMindLiveActivityWidget.swift')
    puts "Encontrado: #{file.path}"
    # Corregir la ruta — el archivo está en EarlyMindLiveActivity/ no en EarlyMindLiveActivity/EarlyMindLiveActivity/
    file.path = 'EarlyMindLiveActivity/EarlyMindLiveActivityWidget.swift'
    puts "Corregido a: #{file.path}"
  end
end

project.save
puts "Proyecto actualizado"
