# frozen_string_literal: true

require_relative 'version'
require 'digest/sha2'
require 'erb'

module ScopedCss
  module Helper
    def scoped_css(&css_block)
      @per_template_outputs ||= {}

      css_content = extract_css_content(&css_block)
      prefix = generate_prefix(css_content)

      prefixed_content, styles = process_css_content(css_content, prefix)

      result = make_html_safe(prefixed_content)
      [result, styles, prefix]
    end

    # Helper to take attribute hashes (or strings for classes) and format them
    # into a string suitable for direct HTML attribute "splatting".
    #
    # Example usage in ERB:
    # <section <%= splat_attributes(@attributes, styles[:section]) %>>
    #   <%= content %>
    # </section>
    #
    # @param args [Array<Hash, String>] One or more attribute hashes or class strings
    # @return [String] A string of HTML attributes (e.g., 'class="foo bar" id="my-id"')
    def splat_attributes(*args)
      combined_attributes = merge_classes(*args)
      result = build_attribute_string(combined_attributes)
      make_html_safe(result)
    end

    private

    def extract_css_content(&css_block)
      return '' unless block_given?

      capture(&css_block)
    end

    def generate_prefix(css_content)
      "a#{Digest::SHA1.hexdigest(css_content)}"[0, 8]
    end

    def process_css_content(css_content, prefix)
      if @per_template_outputs.key?(prefix)
        prefixed_content = Rails.env.local? ? ' <!-- previously output --> ' : ''
        styles = @per_template_outputs[prefix]
      else
        prefixed_content, styles = prefix_css_classes(css_content, prefix)
        @per_template_outputs[prefix] = styles
      end

      [prefixed_content, styles]
    end

    def build_attribute_string(attributes)
      attributes.map do |key, value|
        format_attribute(key, value)
      end.compact.join(' ').strip
    end

    def format_attribute(key, value)
      html_key = key.to_s.gsub('_', '-')

      return html_key if boolean_attribute?(value, html_key)
      return nil if skip_attribute?(value)

      escaped_value = ERB::Util.html_escape(value.to_s)
      "#{html_key}=\"#{escaped_value}\""
    end

    def boolean_attribute?(value, html_key)
      value.is_a?(TrueClass) && !html_key.empty?
    end

    def skip_attribute?(value)
      value.is_a?(FalseClass) || value.to_s.empty?
    end

    def make_html_safe(string)
      string.respond_to?(:html_safe) ? string.html_safe : string
    end

    def prefix_css_classes(css_string, prefix)
      updated_css_string = css_string.dup
      class_name_map = {}
      class_selector_regex = /\.([_a-zA-Z][_a-zA-Z0-9-]*)/

      updated_css_string.gsub!(class_selector_regex) do |_full_match|
        original_class_name = Regexp.last_match[1]
        prefixed_class_name = "#{prefix}-#{original_class_name}"
        class_name_map[original_class_name.to_sym] = prefixed_class_name
        ".#{prefixed_class_name}"
      end

      [updated_css_string, class_name_map]
    end

    def merge_classes(attributes, *css_classes)
      merged_attributes = attributes.dup
      css_class_string = css_classes.compact.join(' ').strip

      existing_class = merged_attributes[:class]
      merged_attributes[:class] = build_class_string(css_class_string, existing_class)

      merged_attributes
    end

    def build_class_string(new_classes, existing_classes)
      return new_classes if existing_classes.nil? || existing_classes.empty?

      "#{new_classes} #{existing_classes}".strip
    end
  end
end
