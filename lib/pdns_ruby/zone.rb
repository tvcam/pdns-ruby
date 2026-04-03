# frozen_string_literal: true

module PdnsRuby
  class Zone
    attr_reader :client, :name, :kind, :serial, :dnssec, :account

    def initialize(client, data)
      @client = client
      @name = data['name'] || data[:name]
      @kind = data['kind'] || data[:kind]
      @serial = data['serial'] || data[:serial]
      @dnssec = data['dnssec'] || data[:dnssec]
      @account = data['account'] || data[:account]
      @data = data
    end

    def rrsets
      zone_data = client.zone(@name.chomp('.'))
      (@data['rrsets'] || @data[:rrsets] || []).map { |r| Rrset.from_api(r) }
    end

    def find_rrset(name, type)
      rrsets.find { |r| r.name == name && r.type == type }
    end

    def update(rrsets)
      client.update_rrsets(@name.chomp('.'), rrsets)
    end

    def add_record(name, type, content, ttl: 3600)
      rrset = Rrset.replace(name: name, type: type, ttl: ttl, records: [{ content: content }])
      update([rrset])
    end

    def delete_record(name, type)
      rrset = Rrset.delete(name: name, type: type)
      update([rrset])
    end

    def delete!
      client.delete_zone(@name.chomp('.'))
    end

    def to_h
      @data
    end
  end
end
