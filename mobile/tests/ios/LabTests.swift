import XCTest

final class LabTests: XCTestCase {
  private let app = XCUIApplication(bundleIdentifier: "com.example.nemomobilelab")

  override func setUp() {
    continueAfterFailure = false
    app.launch()
  }

  func tap(_ title: String) {
    let button = app.buttons[title].firstMatch
    XCTAssertTrue(button.waitForExistence(timeout: 15), title)
    if !button.isHittable { app.swipeUp() }
    button.tap()
  }

  func see(_ label: String) {
    XCTAssertTrue(app.staticTexts[label].firstMatch.waitForExistence(timeout: 12), label)
  }

  func capture(_ name: String) {
    let attachment = XCTAttachment(screenshot: app.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }

  func review() {
    tap("连接演示钱包")
    tap("仅允许查看当前账户")
    tap("核对交易")
  }

  func testTransfer() {
    review()
    capture("wallet")
    tap("改动 1 分")
    tap("确认并离线签名")
    see("金额被修改 · 验签未通过")
    tap("结束会话")
    review()
    tap("超时")
    tap("确认并离线签名")
    see("待查单 · 禁止重发")
    app.terminate()
    app.launch()
    see("待查单 · 禁止重发")
    tap("按原编号模拟查询成功回执")
    see("回执已确认")
  }

  func testOfflineMessage() {
    tap("消息")
    tap("模拟断网")
    let field = app.textFields["消息"]
    XCTAssertTrue(field.waitForExistence(timeout: 5))
    field.tap()
    field.typeText("offline")
    tap("发送")
    capture("messages")
    tap("恢复网络")
    tap("按原编号重试")
    see("#101 · 已送达")
    XCTAssertFalse(app.buttons["按原编号重试"].exists)
  }

  func testListenOnly() {
    tap("语音")
    tap("以听众身份加入")
    capture("room")
    tap("模拟断线")
    tap("重连并保持静音")
    tap("离开房间")
    XCTAssertTrue(app.buttons["以听众身份加入"].waitForExistence(timeout: 5))
  }

  func testWeb() {
    tap("网页")
    tap("查询费率")
    see("sandbox · 25 cents")
    capture("webview")
    tap("请求签名")
    see("请求被拒绝 · 只开放 demo.status")
  }
}
