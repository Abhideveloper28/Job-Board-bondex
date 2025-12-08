module AuthHelpers
  def auth_headers(user)
    token = JsonWebToken.encode(user_id: user.id)

    {
      "Authorization" => "Bearer #{token}",
      "ACCEPT" => "application/json",
      "CONTENT_TYPE" => "application/json"
    }
  end
end
