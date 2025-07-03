import Foundation

public protocol BundleReadable {
  func object(forInfoDictionaryKey key: String) -> Any?
}

public final class BundleReader: BundleReadable {
  private let bundle: Bundle
  
  public init(bundle: Bundle = .main) {
    self.bundle = bundle
  }
  
  public func object(forInfoDictionaryKey key: String) -> Any? {
    bundle.object(forInfoDictionaryKey: key)
  }
}
