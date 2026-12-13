import Foundation

extension HelixEndpoint {
  /// Gets the authenticated broadcaster’s custom Bits Power-ups.
  ///
  /// To specify a broadcaster or filter for Power-ups the calling app can manage, use
  /// ``getCustomPowerUps(powerUpIDs:broadcasterID:onlyManageableRewards:)``.
  ///
  /// - Parameter powerUpIDs: Up to 50 IDs to filter by. An empty array applies no ID filter.
  public static func getCustomPowerUps(
    powerUpIDs: [String] = []
  ) -> HelixEndpoint<[CustomPowerUp]> {
    getCustomPowerUps(powerUpIDs: powerUpIDs, broadcasterID: nil, onlyManageableRewards: nil)
  }

  /// Gets a broadcaster’s custom Bits Power-ups.
  ///
  /// A user access token requires `bits:read` or `channel:manage:power_ups` and must
  /// match the broadcaster. With an app access token, the broadcaster must have
  /// granted the app either scope.
  ///
  /// See the [Twitch reference](
  /// https://dev.twitch.tv/docs/api/reference/bits/#get-custom-power-up
  /// ) for account requirements and request limits.
  ///
  /// - Parameters:
  ///   - powerUpIDs: Up to 50 IDs to filter by. An empty array applies no ID filter.
  ///   - broadcasterID: The broadcaster’s user ID. Required for app tokens and defaults
  ///     to the token’s user ID for user tokens.
  ///   - onlyManageableRewards: Whether to return only Power-ups the calling app can manage.
  public static func getCustomPowerUps(
    powerUpIDs: [String] = [],
    broadcasterID: String? = nil,
    onlyManageableRewards: Bool? = nil
  ) -> HelixEndpoint<[CustomPowerUp]> {
    .init(
      method: "GET", path: "bits/custom_power_ups",
      authentication: .either,
      queryItems: { credentials in
        [
          (
            "broadcaster_id",
            try credentials.resolveUserID(
              broadcasterID, parameter: "broadcaster_id", matchingToken: true)
          ),
          ("only_manageable_rewards", onlyManageableRewards.map(String.init)),
        ] + powerUpIDs.map { ("id", $0) }
      },
      responseType: CustomPowerUp.self, makeResponse: { $0.data })
  }
}

/// A broadcaster’s custom Bits Power-up and its redemption restrictions.
public struct CustomPowerUp: Decodable, Sendable {
  /// The broadcaster’s user ID.
  public let broadcasterID: String
  /// The broadcaster’s login name.
  public let broadcasterLogin: String
  /// The broadcaster’s display name.
  public let broadcasterDisplayName: String
  /// The Power-up ID.
  public let id: String
  /// The Power-up’s title.
  public let title: String
  /// The prompt shown when redeeming the Power-up.
  public let prompt: String
  /// The Bits required for one redemption.
  public let bits: Int
  /// The custom images, if uploaded.
  public let image: CustomRewardImage?
  /// The default Power-up images.
  public let defaultImage: CustomRewardImage
  /// The hexadecimal background color.
  public let backgroundColor: String
  /// Whether the Power-up is enabled.
  public let isEnabled: Bool
  /// Whether redemption requires user input.
  public let isUserInputRequired: Bool
  /// The per-stream redemption limit.
  public let maxPerStreamSetting: RewardSetting
  /// The per-user, per-stream redemption limit.
  public let maxPerUserPerStreamSetting: RewardSetting
  /// The cooldown configuration.
  public let globalCooldownSetting: RewardSetting
  /// Whether redemptions are paused.
  public let isPaused: Bool
  /// Whether the Power-up is in stock.
  public let isInStock: Bool
  /// Redemptions during this stream, when the limit is enabled and the stream is live.
  public let redemptionsRedeemedCurrentStream: Int?
  /// The cooldown expiry, if currently cooling down.
  public let cooldownExpiresAt: Date?

  /// Creates a `CustomPowerUp` value.
  public init(
    broadcasterID: String,
    broadcasterLogin: String,
    broadcasterDisplayName: String,
    id: String,
    title: String,
    prompt: String,
    bits: Int,
    image: CustomRewardImage? = nil,
    defaultImage: CustomRewardImage,
    backgroundColor: String,
    isEnabled: Bool,
    isUserInputRequired: Bool,
    maxPerStreamSetting: RewardSetting,
    maxPerUserPerStreamSetting: RewardSetting,
    globalCooldownSetting: RewardSetting,
    isPaused: Bool,
    isInStock: Bool,
    redemptionsRedeemedCurrentStream: Int? = nil,
    cooldownExpiresAt: Date? = nil
  ) {
    self.broadcasterID = broadcasterID
    self.broadcasterLogin = broadcasterLogin
    self.broadcasterDisplayName = broadcasterDisplayName
    self.id = id
    self.title = title
    self.prompt = prompt
    self.bits = bits
    self.image = image
    self.defaultImage = defaultImage
    self.backgroundColor = backgroundColor
    self.isEnabled = isEnabled
    self.isUserInputRequired = isUserInputRequired
    self.maxPerStreamSetting = maxPerStreamSetting
    self.maxPerUserPerStreamSetting = maxPerUserPerStreamSetting
    self.globalCooldownSetting = globalCooldownSetting
    self.isPaused = isPaused
    self.isInStock = isInStock
    self.redemptionsRedeemedCurrentStream = redemptionsRedeemedCurrentStream
    self.cooldownExpiresAt = cooldownExpiresAt
  }

  enum CodingKeys: String, CodingKey {
    case broadcasterID = "broadcasterId"
    case broadcasterLogin
    case broadcasterDisplayName = "broadcasterName"
    case id, title, prompt, bits, image, defaultImage, backgroundColor
    case isEnabled, isUserInputRequired, maxPerStreamSetting, maxPerUserPerStreamSetting
    case globalCooldownSetting, isPaused, isInStock
    case redemptionsRedeemedCurrentStream, cooldownExpiresAt
  }
}
