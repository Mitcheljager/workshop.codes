class Api::BaseController < ApplicationController
  before_action :set_request_format
  before_action :set_request_headers
  before_action :set_cache_headers

  def index
    render json: {
      message: "Hey!",
      endpoints: [{
        url: api_heroes_url(:json),
        description: "Array of metadata and descriptions of each hero.",
        parameters: [{
          name: "include_lore_entries",
          value: "true",
          description: "Optionally include detailed lore entries for each hero.",
          example: api_heroes_url(:json, include_lore_entries: true)
        }]
      }, {
        url: api_hero_url("Tracer", :json),
        description: "Object of metadata and descriptions for the given hero name. Hero name can be given as approximate slug (Soldier: 76 -> soldier76, Lúcio -> lucio).",
        parameters: [{
          name: "include_lore_entries",
          value: "true",
          description: "Include detailed lore entries.",
          example: api_hero_url("Tracer", :json, include_lore_entries: true)
        }]
      }, {
        url: api_maps_url(:json),
        description: "Array of metadata for each map.",
        parameters: []
      }, {
        url: api_map_url("Hanamura", :json),
        description: "Object of metadata and descriptions for the given map. Map name can be given as approximate slug (Temple of Anubis -> temple-of-anubis, Grímsvötn -> grimsvotn).",
        parameters: []
      }, {
        url: api_abilities_url(:json),
        description: "Array of all abilities with description (if present), tags, and icons.",
        parameters: [{
          name: "name",
          value: "Any string",
          description: "Search for any ability by its name. Ability can can be given as approximate slug (B.O.B. -> bob, Configuration: Artillery -> configuration-artillery)",
          example: api_abilities_url(:json, name: "bob")
        }, {
          name: "tag",
          value: "Any string",
          description: "Search for any ability by any of the given tags. Tags include hero names and ability keys. Tags can can be given as approximate slug (Torbjörn -> torbjorn, Ability 1 -> ability-1)",
          example: api_abilities_url(:json, tag: "torbjorn")
        }]
      }]
    }
  end

  private

  def set_request_format
    request.format = :json
  end

  def set_cache_headers
    headers["Cache-Control"] = "public, max-age=#{10.minutes}"
  end
end
