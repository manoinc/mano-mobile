# Checks every store listing file exists, is filled in and fits its store's limit. Docs: docs/develop/store-listings.md.

ROOT = File.expand_path("../fastlane/metadata", __dir__)
APPS = %w[requester provider].freeze

# path => maximum length in characters
LIMITS = {
  "android/es-419/title.txt" => 30,
  "android/es-419/short_description.txt" => 80,
  "android/es-419/full_description.txt" => 4000,
  "android/es-419/changelogs/default.txt" => 500,
  "ios/metadata/es-MX/name.txt" => 30,
  "ios/metadata/es-MX/subtitle.txt" => 30,
  "ios/metadata/es-MX/promotional_text.txt" => 170,
  "ios/metadata/es-MX/description.txt" => 4000,
  "ios/metadata/es-MX/release_notes.txt" => 4000,
  "ios/metadata/es-MX/keywords.txt" => 100,
  "ios/metadata/es-MX/support_url.txt" => 255,
  "ios/metadata/es-MX/marketing_url.txt" => 255,
  "ios/metadata/es-MX/privacy_url.txt" => 255,
  "ios/metadata/review_information/notes.txt" => 4000,
}.freeze

# Apple counts these two in bytes, so an accent costs two.
IN_BYTES = %w[keywords.txt notes.txt].freeze

# The Promote lane swaps these for secrets; a real number must never be committed.
PLACEHOLDERS = %w[{{REVIEW_PHONE}} {{REVIEW_CODE}}].freeze

errors = APPS.product(LIMITS.to_a).flat_map do |app, (file, limit)|
  path = File.join(ROOT, app, file)
  next ["#{app}/#{file}: missing"] unless File.exist?(path)

  text = File.read(path, encoding: "UTF-8").strip
  length = IN_BYTES.include?(File.basename(file)) ? text.bytesize : text.length
  found = []
  found << "empty" if text.empty?
  found << "#{length} of #{limit} allowed" if length > limit
  found << "not an https URL" if file.end_with?("_url.txt") && !text.match?(%r{\Ahttps://\S+\z})
  found << "must keep #{PLACEHOLDERS.join(' and ')}" if file.end_with?("review_information/notes.txt") && !PLACEHOLDERS.all? { |p| text.include?(p) }
  found.map { |problem| "#{app}/#{file}: #{problem}" }
end

abort(errors.join("\n")) unless errors.empty?
puts "Store listings OK"
