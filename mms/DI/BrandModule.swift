import Factory
import shared

extension Container {
    var brandModule: Factory<BrandModule> {
        self { BrandModule.shared }.singleton
    }
    var portalAppService: Factory<PortalAppService> {
        self { self.brandModule().portal() }
    }
}
