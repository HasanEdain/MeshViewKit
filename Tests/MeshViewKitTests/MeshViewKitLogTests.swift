import Testing
@testable import MeshViewKit

@Suite("Logging")
struct MeshViewKitLogTests {

    /// Hosts filter the kit's events by this name; it is part of the contract.
    @Test func theSubsystemIsTheKitsOwn() {
        #expect(MeshViewKitLog.subsystem == "com.npcdevelopment.meshviewkit")
    }
}
