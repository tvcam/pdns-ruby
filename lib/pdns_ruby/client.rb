# frozen_string_literal: true

module PdnsRuby
  class Client
    attr_reader :host, :api_key, :server_id

    def initialize(host:, api_key:, server_id: 'localhost')
      @host = host.chomp('/')
      @api_key = api_key
      @server_id = server_id
    end

    def zones
      response = get("/api/v1/servers/#{server_id}/zones")
      response.map { |z| Zone.new(self, z) }
    end

    def zone(name)
      data = get("/api/v1/servers/#{server_id}/zones/#{normalize(name)}")
      Zone.new(self, data)
    end

    def zone_exists?(name)
      zone(name)
      true
    rescue NotFoundError
      false
    end

    def create_zone(name, nameservers: [], kind: 'Native', soa_edit_api: 'DEFAULT')
      data = post("/api/v1/servers/#{server_id}/zones", {
        name: normalize(name),
        nameservers: nameservers.map { |ns| normalize(ns) },
        rrsets: [],
        kind: kind,
        soa_edit_api: soa_edit_api
      })
      Zone.new(self, data)
    end

    def delete_zone(name)
      delete("/api/v1/servers/#{server_id}/zones/#{normalize(name)}")
      true
    end

    def update_rrsets(zone_name, rrsets)
      patch("/api/v1/servers/#{server_id}/zones/#{normalize(zone_name)}", {
        rrsets: rrsets.map(&:to_h)
      })
      true
    end

    # HTTP methods

    def get(path)
      request(Net::HTTP::Get, path)
    end

    def post(path, body)
      request(Net::HTTP::Post, path, body)
    end

    def patch(path, body)
      request(Net::HTTP::Patch, path, body)
    end

    def delete(path)
      request(Net::HTTP::Delete, path)
    end

    private

    def request(method_class, path, body = nil)
      uri = URI("#{host}#{path}")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == 'https'

      req = method_class.new(uri)
      req['X-API-Key'] = api_key
      req['Content-Type'] = 'application/json'
      req.body = body.to_json if body

      response = http.request(req)

      case response.code.to_i
      when 200..299
        response.body && !response.body.empty? ? JSON.parse(response.body) : nil
      when 404
        raise NotFoundError, "Not found: #{path}"
      when 401, 403
        raise AuthError, "Unauthorized: #{response.body}"
      when 422
        raise ValidationError, "Validation failed: #{response.body}"
      else
        raise ApiError, "API error #{response.code}: #{response.body}"
      end
    end

    def normalize(name)
      name.end_with?('.') ? name : "#{name}."
    end
  end

  class ApiError < StandardError; end
  class NotFoundError < ApiError; end
  class AuthError < ApiError; end
  class ValidationError < ApiError; end
end
