import XCTest
@testable import Pandemic

final class StartViewModelTests: XCTestCase {

    func testValidSetupAcceptsTwoToFourPlayers() {
        XCTAssertTrue(StartViewModel.isValidSetup(playerCount: 2, roles: [.scientist, .medic]))
        XCTAssertTrue(StartViewModel.isValidSetup(playerCount: 3, roles: [.scientist, .medic, .researcher]))
        XCTAssertTrue(StartViewModel.isValidSetup(
            playerCount: 4, roles: [.scientist, .medic, .researcher, .dispatcher]))
    }

    func testValidSetupRejectsOutOfRangePlayerCount() {
        XCTAssertFalse(StartViewModel.isValidSetup(playerCount: 1, roles: [.scientist]))
        XCTAssertFalse(StartViewModel.isValidSetup(
            playerCount: 5, roles: [.scientist, .medic, .researcher, .dispatcher, .operationsExpert]))
    }

    func testValidSetupRejectsRoleCountMismatch() {
        XCTAssertFalse(StartViewModel.isValidSetup(playerCount: 3, roles: [.scientist, .medic]))
        XCTAssertFalse(StartViewModel.isValidSetup(playerCount: 2, roles: [.scientist, .medic, .researcher]))
    }

    func testValidSetupRejectsDuplicateRoles() {
        XCTAssertFalse(StartViewModel.isValidSetup(playerCount: 2, roles: [.scientist, .scientist]))
    }
}
