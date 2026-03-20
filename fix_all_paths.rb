#!/usr/bin/env ruby
# Fixes ALL file reference paths in the Xcode project.
# Problem: groups have paths (e.g., "EarlyMind") AND files have full paths
# (e.g., "EarlyMind/App/EarlyMindApp.swift"), causing Xcode to concatenate
# them into doubled paths like "EarlyMind/EarlyMind/App/EarlyMindApp.swift".
#
# Fix: make file paths relative to their parent group.

require 'xcodeproj'

PROJECT_PATH = File.join(File.dirname(__FILE__), 'EarlyMind.xcodeproj')
project = Xcodeproj::Project.open(PROJECT_PATH)

# Build the full filesystem path for a group by walking up the tree
def group_fs_path(group)
  parts = []
  current = group
  while current && current.path
    parts.unshift(current.path)
    current = current.parent
  end
  parts.join('/')
end

def fix_group_files(group)
  group_path = group_fs_path(group)

  group.children.each do |child|
    if child.is_a?(Xcodeproj::Project::Object::PBXGroup)
      fix_group_files(child)
    elsif child.respond_to?(:path) && child.path
      next if child.source_tree != '<group>'

      file_path = child.path

      # If file path starts with the group path, strip it
      if group_path && !group_path.empty? && file_path.start_with?(group_path + '/')
        new_path = file_path[group_path.length + 1..]
        puts "  Fix: #{file_path} → #{new_path}"
        child.path = new_path
      end
    end
  end
end

puts "Fixing file reference paths..."
fix_group_files(project.main_group)
project.save
puts "Done. Project saved."
