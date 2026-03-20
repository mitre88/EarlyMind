#!/usr/bin/env ruby
# Corrige las rutas de archivos que están duplicadas por el grupo

require 'xcodeproj'

PROJECT_PATH = File.join(File.dirname(__FILE__), 'EarlyMind.xcodeproj')
project = Xcodeproj::Project.open(PROJECT_PATH)

# El problema: el grupo LA tiene path='EarlyMindLiveActivity'
# y el archivo tiene path='EarlyMindLiveActivity/EarlyMindLiveActivityWidget.swift'
# Esto resulta en EarlyMindLiveActivity/EarlyMindLiveActivity/EarlyMindLiveActivityWidget.swift

# Solución: cambiar el path del archivo a solo 'EarlyMindLiveActivityWidget.swift'
# para que sea relativo al grupo

project.files.each do |file|
  if file.path == 'EarlyMindLiveActivity/EarlyMindLiveActivityWidget.swift'
    puts "Antes: path=#{file.path}, name=#{file.name}, sourceTree=#{file.source_tree}"
    file.path = 'EarlyMindLiveActivityWidget.swift'
    file.name = 'EarlyMindLiveActivityWidget.swift'
    puts "Después: path=#{file.path}"
  end
end

# Verificar todos los archivos de la app — mismo problema con paths dobles
project.files.each do |file|
  next unless file.path
  # Si el path empieza con EarlyMind/ y el grupo padre también es EarlyMind
  # el archivo ya debería funcionar
end

project.save
puts "Proyecto actualizado correctamente"
