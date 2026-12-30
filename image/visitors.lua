--- What the front door does with the visitors.
local cjson = require "cjson.safe"
local random = require "resty.random"

local _M = {}

local SESSION_SECONDS = 12 * 3600
local IPV6_NETWORK_BYTES = 8

-- Lost when the demonstration stops: nobody can find an address from its alias.
local salt = random.bytes(16)

--- An address that stands for the one of a visitor, in 198.18.0.0/15, which is on no
-- network. The portal shows it to everyone, for example after an attack.
function _M.alias(address)
  if #address > 4 then
    address = address:sub(1, IPV6_NETWORK_BYTES)
  end
  local a, b, c = ngx.md5_bin(salt .. address):byte(1, 3)
  return ("198.%d.%d.%d"):format(18 + a % 2, b, c)
end

local function answer(status, document)
  ngx.status = status
  ngx.header["Content-Type"] = "application/json"
  ngx.header["Cache-Control"] = "no-store"
  ngx.say(cjson.encode(document))
end

--- Answers like the Admin API to who signs in or out. The token and the key mean nothing:
-- the front door puts the one of the account "demo" on every request.
function _M.sign_in()
  local method = ngx.req.get_method()
  if method == "DELETE" then
    return ngx.exit(204)
  end
  if method ~= "POST" and method ~= "PUT" then
    return ngx.exit(403)
  end
  ngx.req.discard_body()
  if method == "PUT" then
    return answer(200, { key = "demo" })
  end
  local expires_at = os.date("!%Y-%m-%dT%H:%M:%SZ", ngx.time() + SESSION_SECONDS)
  answer(201, { token = "demo", expires_at = expires_at })
end

return _M
