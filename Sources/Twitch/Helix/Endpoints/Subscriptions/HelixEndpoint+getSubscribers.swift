import Foundation

extension HelixEndpoint {
  /// Gets the authenticated broadcaster’s subscriptions and subscription points.
  ///
  /// With a user access token, requires `channel:read:subscriptions`.
  ///
  /// For user-token requests, the broadcaster must be the token’s user.
  ///
  /// See the [Twitch reference](
  /// https://dev.twitch.tv/docs/api/reference/subscriptions/#get-broadcaster-subscriptions
  /// ) for request limits and account requirements.
  ///
  /// The request uses the executing client’s user ID for `broadcaster_id`.
  ///
  /// - Parameters:
  ///   - broadcasterID: The acting user ID. Required with app tokens; otherwise defaults
  ///     to the user token’s identity.
  ///   - userIDs: The user IDs to include in the request. Defaults to `[]`.
  ///   - limit: The maximum number of results to request; `nil` uses Twitch’s default.
  ///   - afterCursor: The pagination cursor for the next page; `nil` starts without an
  ///     after cursor.
  ///   - beforeCursor: The pagination cursor for the previous page; `nil` omits it.
  public static func getSubscribers(
    userIDs: [String] = [],
    limit: Int? = nil,
    after afterCursor: String? = nil,
    before beforeCursor: String? = nil,
    broadcasterID: String? = nil
  ) -> HelixEndpoint<SubscribersResponse> {
    .init(
      method: "GET", path: "subscriptions",
      authentication: .either,
      queryItems: { credentials in
        [
          (
            "broadcaster_id",
            try credentials.resolveUserID(
              broadcasterID, parameter: "broadcaster_id", matchingToken: true)
          ),
          ("first", limit.map(String.init)),
          ("after", afterCursor),
          ("before", beforeCursor),
        ] + userIDs.map { ("user_id", $0) }
      },
      responseType: Subscriber.self,
      makeResponse: {
        SubscribersResponse(
          subscribers: $0.data,
          total: $0.total,
          points: $0.points,
          cursor: $0.pagination?.cursor)
      })
  }
}

/// A page of channel subscribers, subscription totals, and the next cursor.
public struct SubscribersResponse: Sendable {
  /// The channel subscribers.
  public let subscribers: [Subscriber]

  /// The number of subscriptions across all pages; omitted for user ID filters.
  public let total: Int?
  /// The total subscription points; omitted for user ID filters.
  public let points: Int?

  /// The pagination cursor to pass when requesting another page.
  public let cursor: String?

  /// Creates a `SubscribersResponse` value.
  public init(
    subscribers: [Subscriber] = [],
    total: Int? = nil,
    points: Int? = nil,
    cursor: String? = nil
  ) {
    self.subscribers = subscribers
    self.total = total
    self.points = points
    self.cursor = cursor
  }
}

/// A channel subscriber’s account, tier, and gift metadata.
public struct Subscriber: Decodable, Sendable {
  /// The Twitch user ID.
  public let userID: String
  /// The user’s login name.
  public let userLogin: String
  /// The user’s display name.
  public let userDisplayName: String

  /// The Twitch user ID of the broadcaster.
  public let broadcasterID: String
  /// The login name of the broadcaster.
  public let broadcasterLogin: String
  /// The display name of the broadcaster.
  public let broadcasterDisplayName: String

  /// The gifter’s identity; `nil` means the subscription was not gifted.
  public let gifter: SubscriptionGifter?

  /// The subscription plan name.
  public let planName: String
  /// The subscription tier.
  public let tier: SubscriptionTier

  /// Whether the subscription is currently in a free trial.
  public let isFreeTrial: Bool

  /// Creates a `Subscriber` value.
  public init(
    userID: String,
    userLogin: String,
    userDisplayName: String,
    broadcasterID: String,
    broadcasterLogin: String,
    broadcasterDisplayName: String,
    gifter: SubscriptionGifter? = nil,
    planName: String,
    tier: SubscriptionTier,
    isFreeTrial: Bool = false
  ) {
    self.userID = userID
    self.userLogin = userLogin
    self.userDisplayName = userDisplayName
    self.broadcasterID = broadcasterID
    self.broadcasterLogin = broadcasterLogin
    self.broadcasterDisplayName = broadcasterDisplayName
    self.gifter = gifter
    self.planName = planName
    self.tier = tier
    self.isFreeTrial = isFreeTrial
  }

  enum CodingKeys: String, CodingKey {
    case userID = "userId"
    case userLogin
    case userDisplayName = "userName"
    case broadcasterID = "broadcasterId"
    case broadcasterLogin
    case broadcasterDisplayName = "broadcasterName"
    case isGift
    case gifterID = "gifterId"
    case gifterLogin
    case gifterDisplayName = "gifterName"
    case planName
    case tier
    case isFreeTrial
  }

  /// Decodes a subscriber, including gifter details only for gifted subscriptions.
  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)

    self.userID = try container.decode(String.self, forKey: .userID)
    self.userLogin = try container.decode(String.self, forKey: .userLogin)
    self.userDisplayName = try container.decode(String.self, forKey: .userDisplayName)

    self.broadcasterID = try container.decode(String.self, forKey: .broadcasterID)
    self.broadcasterLogin = try container.decode(String.self, forKey: .broadcasterLogin)
    self.broadcasterDisplayName = try container.decode(
      String.self, forKey: .broadcasterDisplayName)

    if try container.decode(Bool.self, forKey: .isGift) {
      self.gifter = .init(
        id: try container.decode(String.self, forKey: .gifterID),
        login: try container.decode(String.self, forKey: .gifterLogin),
        displayName: try container.decode(String.self, forKey: .gifterDisplayName))
    } else {
      self.gifter = nil
    }

    self.planName = try container.decode(String.self, forKey: .planName)
    self.tier = try container.decode(SubscriptionTier.self, forKey: .tier)
    self.isFreeTrial = try container.decode(Bool.self, forKey: .isFreeTrial)
  }
}
