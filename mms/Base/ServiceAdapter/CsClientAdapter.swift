import Combine
import Foundation
import KMPNativeCoroutinesAsync
import KMPNativeCoroutinesCombine
import shared

class CsClientAdapter {
    private let client: CSClient

    init(brandModule: BrandModule) {
        client = brandModule.csClient()
    }

    var connection: AnyPublisher<Connection.Status, any Error> {
        createPublisher(for: client.connection)
    }

    var messages: AnyPublisher<[CustomerServiceDTO.ChatMessage], any Error> {
        createPublisher(for: client.messages)
    }

    var unReadMessages: AnyPublisher<[CustomerServiceDTO.ChatMessage], any Error> {
        createPublisher(for: client.unReadMessages)
    }

    var isMaintenance: AnyPublisher<Bool, any Error> {
        createPublisher(for: client.isMaintenance)
            .map { data in data.boolValue }
            .eraseToAnyPublisher()
    }

    func refreshChatRoom() -> AnyPublisher<CustomerServiceDTO.ChatRoom, any Error> {
        createPublisher(for: client.refreshChatRoom())
    }

    func hasPreChatSurvey() async throws -> Bool {
        try await asyncFunction(for: client.hasPreChatSurvey()).boolValue
    }

    func getPreChatSurvey() async throws -> CustomerServiceDTO.CSSurvey {
        try await asyncFunction(for: client.getPreChatSurvey())
    }

    func connectWith(answers: CustomerServiceDTO.CSSurveyAnswers? = nil) async throws {
        try await asyncFunction(for: client.connectWith(answers: answers))
    }

    func close(force: Bool = false) async throws {
        try await asyncFunction(for: client.close(force: force))
    }

    func hasExitSurvey() async throws -> Bool {
        try await asyncFunction(for: client.hasExitSurvey()).boolValue
    }

    func getExitSurvey() async throws -> CustomerServiceDTO.CSSurvey {
        try await asyncFunction(for: client.getExitSurvey())
    }

    func answerExitSurvey(roomId: String, answers: CustomerServiceDTO.CSSurveyAnswers? = nil) async throws {
        try await asyncFunction(for: client.answerExitSurvey(roomId: roomId, answers: answers))
    }

    func send(message: String) async throws {
        try await asyncFunction(for: client.send(message: message))
    }

    func send(images: [String]) async throws {
        try await asyncFunction(for: client.send(images: images))
    }

    func typing(message: String) async throws {
        try await asyncFunction(for: client.typing(message: message))
    }

    func markRead() async throws {
        try await asyncFunction(for: client.markRead())
    }

    func autoRead(enable: Bool) async throws {
        try await asyncFunction(for: client.autoRead(enable: enable))
    }

    func checkConnection() async throws -> Connection.Status {
        try await asyncFunction(for: client.checkConnection())
    }

    func postOfflineMessage(string: String, email: String) async throws {
        try await asyncFunction(for: client.postOfflineMessage(string: string, email: email))
    }
}
