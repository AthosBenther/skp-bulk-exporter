module ComponentExporter
  def self.export_components_to_fbx(component_array, output_folder)
    model = Sketchup.active_model
    selection = model.selection

    # Clean the base output path to use forward slashes
    output_folder = output_folder.chomp("/")

    # Ensure the root directory exists
    Dir.mkdir(output_folder) unless Dir.exist?(output_folder)

    # Keep track of processed definitions to avoid redundant exports globally
    @processed_definitions = []

    model.start_operation("Export Components Recursively by Tag to FBX", true)

    # Process the initial array (or nested items)
    process_entities(component_array, output_folder, selection, model)

    # Clear selection when done
    selection.clear
    model.commit_operation
  end

  def self.process_entities(entities_enumerable, output_folder, selection, model)
    entities_enumerable.each do |entity|
      next unless entity.is_a?(Sketchup::ComponentInstance)

      # Check tag name, default to "Untagged" if none assigned
      tag_name = entity.layer ? entity.layer.name : "Untagged"

      # Completely ignore/skip Untagged components
      next if tag_name == "Untagged"

      definition = entity.definition
      
      # If it's tagged as "Objects", look inside its definition's entities recursively
      if tag_name == "Objects"
        process_entities(definition.entities, output_folder, selection, model)
      end

      # Skip if this definition was already exported
      next if @processed_definitions.include?(definition)
      @processed_definitions << definition

      # Sanitize the tag name to ensure valid folder naming
      safe_tag_name = tag_name.to_s.gsub(/[^a-zA-Z0-9\-_]/, "_")

      # Create the specific subfolder path based on the tag
      tag_folder = "#{output_folder}/#{safe_tag_name}"
      Dir.mkdir(tag_folder) unless Dir.exist?(tag_folder)

      # Clean up definition name for a valid file name
      def_name = definition.name.gsub(/[\/\\?%*:|"<>]/, "_")
      file_path = "#{tag_folder}/#{def_name}.fbx"

      # Clear selection and select only instances of this definition
      selection.clear
      instances = definition.instances
      selection.add(instances)

      # Export selection to FBX using export options
      options = {
        :selectionset_only => true,
        :triangulated_faces => true,
        :swap_yz => true
      }

      success = model.export(file_path, options)
      
      if success
        puts "Successfully exported: #{safe_tag_name}/#{def_name}.fbx"
      else
        puts "Failed to export: #{safe_tag_name}/#{def_name}.fbx"
      end
    end
  end
end