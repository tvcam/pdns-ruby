# frozen_string_literal: true

module PdnsRuby
  class Rrset
    attr_accessor :name, :type, :ttl, :changetype, :records

    def initialize(name:, type:, ttl: 3600, changetype: 'REPLACE', records: [])
      @name = name
      @type = type
      @ttl = ttl
      @changetype = changetype
      @records = records
    end

    def self.replace(name:, type:, ttl: 3600, records: [])
      new(name: name, type: type, ttl: ttl, changetype: 'REPLACE', records: records.map { |r|
        r.is_a?(Hash) ? { content: r[:content], disabled: r.fetch(:disabled, false) } : r
      })
    end

    def self.delete(name:, type:)
      new(name: name, type: type, ttl: 0, changetype: 'DELETE', records: [])
    end

    def self.from_api(data)
      new(
        name: data['name'] || data[:name],
        type: data['type'] || data[:type],
        ttl: data['ttl'] || data[:ttl] || 3600,
        changetype: 'REPLACE',
        records: (data['records'] || data[:records] || []).map { |r|
          { content: r['content'] || r[:content], disabled: r['disabled'] || r[:disabled] || false }
        }
      )
    end

    def to_h
      {
        name: name,
        type: type,
        ttl: ttl,
        changetype: changetype,
        records: records
      }
    end
  end
end
