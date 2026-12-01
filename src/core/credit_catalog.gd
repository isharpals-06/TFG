extends RefCounted

static func asset_provenance() -> String:
	return FileAccess.get_file_as_string("res://design/assets/ASSET_CREDITS.md")

static func engine_notices() -> String:
	var sections := PackedStringArray(["Godot Engine\n\n" + Engine.get_license_text(), "Bundled component copyright notices"])
	for component in Engine.get_copyright_info():
		var lines := PackedStringArray([str(component.get("name", ""))])
		for part in component.get("parts", []):
			for owner in part.get("copyright", []):
				lines.append(str(owner))
			lines.append("License: " + str(part.get("license", "")))
			lines.append("Files: " + ", ".join(part.get("files", [])))
		sections.append("\n".join(lines))
	sections.append("Bundled license texts")
	var licenses := Engine.get_license_info()
	var names := licenses.keys()
	names.sort()
	for license_name in names:
		sections.append(str(license_name) + "\n\n" + str(licenses[license_name]))
	return "\n\n".join(sections)
