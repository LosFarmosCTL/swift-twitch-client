extension HelixEndpoint {
  /// Deletes a custom Bits Power-up created by the calling app.
  ///
  /// A user access token requires `channel:manage:power_ups` and must match the
  /// broadcaster. With an app access token, the broadcaster must have granted the
  /// app that scope.
  ///
  /// See the [Twitch reference](
  /// https://dev.twitch.tv/docs/api/reference/bits/#delete-custom-power-up
  /// ) for account requirements.
  ///
  /// - Parameters:
  ///   - powerUpID: The ID of the Power-up to delete.
  ///   - broadcasterID: The broadcaster’s user ID. Required for app tokens and defaults
  ///     to the token’s user ID for user tokens.
  public static func deleteCustomPowerUp(
    _ powerUpID: String,
    broadcasterID: String? = nil
  ) -> HelixEndpoint<Void> {
    .init(
      method: "DELETE", path: "bits/custom_power_ups",
      authentication: .either,
      queryItems: { credentials in
        [
          (
            "broadcaster_id",
            try credentials.resolveUserID(
              broadcasterID, parameter: "broadcaster_id", matchingToken: true)
          ),
          ("id", powerUpID),
        ]
      })
  }
}
