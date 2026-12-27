require "./spec_helper"

private class PathClient < HTTP::Client
  getter paths = [] of String

  def initialize
    super("127.0.0.1", 1)
  end

  def post(path : String, headers : HTTP::Headers? = nil, body = nil) : HTTP::Client::Response
    @paths << path
    HTTP::Client::Response.new(200, body: %({"results":[{}]}))
  end
end

private def query_path(uri : String) : String
  client = PathClient.new
  connection = Rqlite::Connection.new(DB::Connection::Options.new, Rqlite::Connection::Options.from_uri(URI.parse(uri)),
    client_builder: ->(_uri : URI, _timeout : Time::Span) : HTTP::Client { client })
  connection.query_statement([JSON::Any.new("SELECT 1")])
  client.paths.first
end

describe "freshness" do
  it "is sent with level=none" do
    query_path("rqlite://localhost/?level=none&freshness=1s").should contain("freshness=1s")
  end

  it "is not sent with other levels, for which it has no meaning" do
    query_path("rqlite://localhost/?level=weak&freshness=1s").should_not contain("freshness")
  end
end
