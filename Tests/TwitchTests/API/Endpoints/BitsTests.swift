import Foundation
import Testing

@testable import Twitch

struct BitsTests {
  private let harness = HelixTestHarness()

  @Test
  func getCustomPowerUps() async throws {
    let url = try #require(
      URL(
        string:
          "https://api.twitch.tv/helix/bits/custom_power_ups?broadcaster_id=1234&id=reward"
      ))

    await harness.session.stub(url: url, body: MockedData.getCustomPowerUpsJSON)

    let powerUps =
      (try await harness.twitch.helix(
        for: .getCustomPowerUps(powerUpIDs: ["reward"]))).value

    #expect(powerUps.count == 1)
    let powerUp = try #require(powerUps.first)
    #expect(powerUp.id == "92af127c-7326-4483-a52b-b0da0be61c02")
    #expect(powerUp.broadcasterID == "274637212")
    #expect(powerUp.title == "game analysis")
    #expect(powerUp.bits == 100)
    #expect(powerUp.image == nil)
    #expect(powerUp.defaultImage.url4x.hasSuffix("112x112.png"))
    #expect(powerUp.maxPerStreamSetting.isEnabled == false)
  }

  @Test
  func getManageableCustomPowerUpsWithAppToken() async throws {
    let harness = HelixTestHarness(
      credentials: .app(accessToken: "app-token", clientID: "client-id"))
    let url = try #require(
      URL(
        string:
          "https://api.twitch.tv/helix/bits/custom_power_ups?broadcaster_id=274637212&only_manageable_rewards=true"
      ))

    await harness.session.stub(url: url, body: MockedData.getCustomPowerUpsJSON)

    let powerUps =
      (try await harness.twitch.helix(
        for: .getCustomPowerUps(broadcasterID: "274637212", onlyManageableRewards: true))).value

    #expect(powerUps.first?.broadcasterID == "274637212")
  }

  @Test
  func createCustomPowerUp() async throws {
    let url = try #require(
      URL(string: "https://api.twitch.tv/helix/bits/custom_power_ups?broadcaster_id=1234"))

    await harness.session.stub(url: url, method: "POST", body: MockedData.getCustomPowerUpsJSON)

    let powerUp =
      (try await harness.twitch.helix(
        for: .createCustomPowerUp(title: "game analysis", bits: 100, backgroundColor: "#00FF00")))
      .value

    #expect(powerUp.title == "game analysis")
    #expect(powerUp.bits == 100)
    let body = try #require(await harness.session.lastRequest()?.httpBody)
    let fields = try #require(JSONSerialization.jsonObject(with: body) as? [String: Any])
    #expect(fields["title"] as? String == "game analysis")
    #expect(fields["bits"] as? Int == 100)
    #expect(fields["background_color"] as? String == "#00FF00")
  }

  @Test
  func updateCustomPowerUpWithAppToken() async throws {
    let harness = HelixTestHarness(
      credentials: .app(accessToken: "app-token", clientID: "client-id"))
    let powerUpID = "92af127c-7326-4483-a52b-b0da0be61c02"
    let url = try #require(
      URL(
        string: "https://api.twitch.tv/helix/bits/custom_power_ups"
          + "?broadcaster_id=274637212&id=\(powerUpID)"
      ))

    await harness.session.stub(url: url, method: "PATCH", body: MockedData.getCustomPowerUpsJSON)

    let powerUp =
      (try await harness.twitch.helix(
        for: .updateCustomPowerUp(powerUpID, broadcasterID: "274637212", isPaused: false))).value

    #expect(powerUp.id == powerUpID)
    #expect(powerUp.isPaused == false)
    let body = try #require(await harness.session.lastRequest()?.httpBody)
    let fields = try #require(JSONSerialization.jsonObject(with: body) as? [String: Bool])
    #expect(fields == ["is_paused": false])
  }

  @Test
  func deleteCustomPowerUp() async throws {
    let url = try #require(
      URL(string: "https://api.twitch.tv/helix/bits/custom_power_ups?broadcaster_id=1234&id=reward")
    )

    await harness.session.stub(url: url, method: "DELETE", status: 204)

    try await harness.twitch.helix(for: .deleteCustomPowerUp("reward"))
  }

  @Test
  func getExtensionTransactions() async throws {
    let harness = HelixTestHarness(
      credentials: .app(accessToken: "app-token", clientID: "client-id"))
    let url = try #require(
      URL(
        string:
          "https://api.twitch.tv/helix/extensions/transactions?extension_id=extension&id=one&id=two&first=2&after=next"
      ))

    await harness.session.stub(url: url, body: MockedData.getExtensionTransactionsJSON)

    let page =
      (try await harness.twitch.helix(
        for: .getExtensionTransactions(
          extensionID: "extension", transactionIDs: ["one", "two"], limit: 2,
          after: "next")
      )).value
    let transactions = page.transactions
    let cursor = page.cursor

    #expect(cursor == "cursorString")
    #expect(transactions.count == 2)
    let transaction = try #require(transactions.first)
    #expect(transaction.id == "74c52265-e214-48a6-91b9-23b6014e8041")
    #expect(transaction.broadcasterID == "439964613")
    #expect(transaction.userID == "424596340")
    #expect(transaction.productType == "BITS_IN_EXTENSION")
    #expect(transaction.productData.sku == "testSku100")
    #expect(transaction.productData.cost.amount == 100)
    #expect(transaction.productData.displayName == "Test Product 100")
  }

  @Test
  func getBitsLeaderboard() async throws {
    let url = try #require(
      URL(
        string: "https://api.twitch.tv/helix/bits/leaderboard?count=2&period=all"))

    await harness.session.stub(
      url: url,
      body: MockedData.getBitsLeaderboardJSON)

    let leaderboard =
      (try await harness.twitch.helix(
        for: .getBitsLeaderboard(
          count: 2, period: .all,
          startedAt: nil))).value

    #expect(leaderboard.total == 2)
    #expect(leaderboard.leaders.count == 2)

    #expect(leaderboard.leaders.first?.userID == "158010205")
    #expect(leaderboard.leaders.first?.rank == 1)
    #expect(leaderboard.leaders.first?.score == 12543)

    #expect(leaderboard.startDate == nil)
    #expect(leaderboard.endDate == nil)
  }

  @Test
  func getCheermotes() async throws {
    let url = try #require(URL(string: "https://api.twitch.tv/helix/bits/cheermotes"))

    await harness.session.stub(
      url: url,
      body: MockedData.getCheermotesJSON)

    let cheermotes = (try await harness.twitch.helix(for: .getCheermotes())).value

    #expect(cheermotes.count == 1)

    let cheermote = cheermotes.first
    #expect(cheermote?.prefix == "Cheer")
    #expect(cheermote?.type == "global_first_party")
    #expect(cheermote?.order == 1)
    #expect(cheermote?.lastUpdated.formatted(.iso8601) == "2018-05-22T00:06:04Z")
    #expect(cheermote?.isCharitable == false)

    let tier = cheermote?.tiers.first
    #expect(tier?.minBits == 1)
    #expect(tier?.id == "1")
    #expect(tier?.color == "#979797")
    #expect(tier?.canCheer == true)
    #expect(tier?.showInBitsCard == true)
    #expect(
      tier?.images.dark.animated.url1x
        == "https://d3aqoihi2n8ty8.cloudfront.net/actions/cheer/dark/animated/1/1.gif")
    #expect(
      tier?.images.light.staticImages.url2x
        == "https://d3aqoihi2n8ty8.cloudfront.net/actions/cheer/light/static/1/2.png")
  }

}
