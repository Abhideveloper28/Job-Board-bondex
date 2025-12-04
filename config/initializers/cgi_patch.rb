require "cgi"

class CGI
  @@accept_charset = nil unless class_variable_defined?(:@@accept_charset)
end
