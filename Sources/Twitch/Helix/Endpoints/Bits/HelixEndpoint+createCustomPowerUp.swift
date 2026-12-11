extension HelixEndpoint {
  /// Creates a custom Bits Power-up in a broadcaster’s channel.
  ///
  /// A user access token requires `channel:manage:power_ups` and must match the
  /// broadcaster. With an app access token, the broadcaster must have granted the
  /// app that scope.
  ///
  /// See the [Twitch reference](
  /// https://dev.twitch.tv/docs/api/reference/bits/#create-custom-power-up
  /// ) for request limits and account requirements.
  ///
  /// - Parameters:
  ///   - title: The title shown to viewers.
  ///   - bits: The Bits required for one redemption.
  ///   - broadcasterID: The broadcaster’s user ID. Required for app tokens and defaults
  ///     to the token’s user ID for user tokens.
  ///   - prompt: The prompt shown when redeeming the Power-up.
  ///   - isEnabled: Whether viewers can see the Power-up.
  ///   - backgroundColor: The background color as a hexadecimal string.
  ///   - isUserInputRequired: Whether redemption requires user input.
  ///   - isMaxPerStreamEnabled: Whether to enforce the per-stream redemption limit.
  ///   - maxPerStream: The maximum redemptions per stream.
  ///   - isMaxPerUserPerStreamEnabled: Whether to enforce the per-user, per-stream limit.
  ///   - maxPerUserPerStream: The maximum redemptions per user per stream.
  ///   - isGlobalCooldownEnabled: Whether to enforce a cooldown between redemptions.
  ///   - globalCooldownSeconds: The cooldown duration in seconds.
  public static func createCustomPowerUp(
    title: String,
    bits: Int,
    broadcasterID: String? = nil,
    prompt: String? = nil,
    isEnabled: Bool? = nil,
    backgroundColor: String? = nil,
    isUserInputRequired: Bool? = nil,
    isMaxPerStreamEnabled: Bool? = nil,
    maxPerStream: Int? = nil,
    isMaxPerUserPerStreamEnabled: Bool? = nil,
    maxPerUserPerStream: Int? = nil,
    isGlobalCooldownEnabled: Bool? = nil,
    globalCooldownSeconds: Int? = nil
  ) -> HelixEndpoint<CustomPowerUp> {
    .init(
      method: "POST", path: "bits/custom_power_ups",
      authentication: .either,
      queryItems: { credentials in
        [
          (
            "broadcaster_id",
            try credentials.resolveUserID(
              broadcasterID, parameter: "broadcaster_id", matchingToken: true)
          )
        ]
      },
      body: { _ in
        CreateCustomPowerUpBody(
          title: title,
          bits: bits,
          prompt: prompt,
          isEnabled: isEnabled,
          backgroundColor: backgroundColor,
          isUserInputRequired: isUserInputRequired,
          isMaxPerStreamEnabled: isMaxPerStreamEnabled,
          maxPerStream: maxPerStream,
          isMaxPerUserPerStreamEnabled: isMaxPerUserPerStreamEnabled,
          maxPerUserPerStream: maxPerUserPerStream,
          isGlobalCooldownEnabled: isGlobalCooldownEnabled,
          globalCooldownSeconds: globalCooldownSeconds)
      },
      responseType: CustomPowerUp.self,
      makeResponse: { try $0.requireFirst() })
  }
}

private struct CreateCustomPowerUpBody: Encodable, Sendable {
  let title: String
  let bits: Int
  let prompt: String?
  let isEnabled: Bool?
  let backgroundColor: String?
  let isUserInputRequired: Bool?
  let isMaxPerStreamEnabled: Bool?
  let maxPerStream: Int?
  let isMaxPerUserPerStreamEnabled: Bool?
  let maxPerUserPerStream: Int?
  let isGlobalCooldownEnabled: Bool?
  let globalCooldownSeconds: Int?
}
