# --- CONFIGURATION ---
Object.send(:remove_const, :AUTO_MASP_TARGET_FOLDER) if Object.const_defined?(:AUTO_MASP_TARGET_FOLDER)
AUTO_MASP_TARGET_FOLDER = "D:/Mod Making/RoN/CMFP-Files-1384-BP-1-1773923780/ReadyOrNot/Content/Mods/AthosBenther/MASP/RAW/Models/MASP"

# --- DEPENDENCIES ---
ruby_dir = File.dirname(__FILE__)
load File.join(ruby_dir, "ComponentExporter.rb")
load File.join(ruby_dir, "ComponentJsonExporter.rb")
load File.join(ruby_dir, "ComponentToJson.rb")

module AutoMASP
  def self.export_selected_to_fbx
    model = Sketchup.active_model
    my_components = model.selection.grep(Sketchup::ComponentInstance)
    
    if my_components.empty?
      UI.messagebox("No components selected! Please select components to export.")
      return
    end

    ComponentExporter.export_components_to_fbx(my_components, AUTO_MASP_TARGET_FOLDER)
  end

  def self.serialize_json_instances
    ComponentToJson.process_toJson(AUTO_MASP_TARGET_FOLDER)
  end

  def self.open_target_folder
    UI.openURL("file:///#{AUTO_MASP_TARGET_FOLDER}")
  end
end

# --- MENU INTEGRATION (Prevent Duplicates) ---
if !defined?($automaap_menu_added) || !$automaap_menu_added
  automaap_menu = UI.menu("Plugins").add_submenu("AutoMASP")
  automaap_menu.add_item("Export Selected to FBX") {
    AutoMASP.export_selected_to_fbx
  }
  automaap_menu.add_item("Serialize Json Instances") {
    AutoMASP.serialize_json_instances
  }
  automaap_menu.add_item("Open Target Folder") {
    AutoMASP.open_target_folder
  }
  $automaap_menu_added = true
end

if !defined?($automasp_reload_timer) || !$automasp_reload_timer
  ruby_dir = File.dirname(__FILE__)
  watched_files = [
    File.expand_path(__FILE__),
    File.join(ruby_dir, "ComponentExporter.rb"),
    File.join(ruby_dir, "ComponentJsonExporter.rb"),
    File.join(ruby_dir, "ComponentToJson.rb")
  ]
  watched_mtimes = {}
  watched_files.each do |path|
    watched_mtimes[path] = File.mtime(path)
  end

  $automasp_reload_timer = UI.start_timer(1, true) do
    files_changed = false
    watched_files.each do |path|
      modified_at = File.mtime(path)
      if modified_at != watched_mtimes[path]
        watched_mtimes[path] = modified_at
        files_changed = true
      end
    end

    if files_changed
      puts "AutoMASP Ruby files changed; reloading."
      load File.expand_path(__FILE__)
    end
  end
end