import Factory
import shared

extension Container {
    var brandModule: Factory<BrandModule> {
        self {
            doInitKoin(networkConfig: self.networkConfig(), baseConfig: self.configurationService())
            return BrandModule.shared
        }.singleton
    }

    var playerAdapter: Factory<PlayerAdapter> {
        self { PlayerAdapter(playerService: self.brandModule().player()) }
    }

    var portalAdapter: Factory<PortalAdapter> {
        self { PortalAdapterImpl(brandModule: self.brandModule()) }
    }

    var registerAdapter: Factory<RegisterAdapter> {
        self { RegisterAdapter(brandModule: self.brandModule()) }.cached
    }

    var forgetPasswordAdapter: Factory<ForgetPasswordAdapter> {
        self { ForgetPasswordAdapter(brandModule: self.brandModule()) }
    }

    var resetPasswordAdapter: Factory<ResetPasswordAdapter> {
        self { ResetPasswordAdapter(brandModule: self.brandModule()) }.cached
    }
    
    var loginAdapter: Factory<LoginAdapter> {
        self { LoginAdapter(brandModule: self.brandModule(), contextConfiguration: self.contextConfiguration()) }
    }

    var loginStateAdapter: Factory<LoginStateAdapter> {
        self { LoginStateAdapter(brandModule: self.brandModule()) }
    }

    var csClientAdapter: Factory<CsClientAdapter> {
        self { CsClientAdapter(client: self.brandModule().csClient()) }
    }

    var csMarketingAdapter: Factory<CsMarketingAdapter> {
        self { CsMarketingAdapter(appService: self.brandModule().csMarketing()) }
    }

    var csHistoryAdapter: Factory<CsHistoryAdapter> {
        self { CsHistoryAdapter(appService: self.brandModule().csHistory()) }
    }

    var casinoAdapter: Factory<CasinoAdapter> {
        self { CasinoAdapter(appService: self.brandModule().casino()) }.singleton
    }

    var profileAdapter: Factory<ProfileAdapter> {
        self { ProfileAdapter(profileService: self.brandModule().memberProfile()) }
    }
    
    var profileSetNewEmailAdapter: Factory<ProfileSetNewEmailAdapter> {
        self { ProfileSetNewEmailAdapter(profileService: self.brandModule().setNewEmail()) }.cached
    }
    
    var profileVerifyOldEmailAdapter: Factory<ProfileVerifyOldEmailAdapter> {
        self { ProfileVerifyOldEmailAdapter(profileService: self.brandModule().resetEmail()) }.cached
    }
    
    var imageAdapter: Factory<ImageAdapter> {
        self { ImageAdapter(brandModule: self.brandModule()) }
    }
    
    var lobbyAdapter: Factory<LobbyAdapter> {
        self { LobbyAdapter(brandModule: self.brandModule()) }
    }
    
    var depositAdapter: Factory<DepositAdapter> {
        self { DepositAdapter(brandModule: self.brandModule()) }
    }
    
    var withdrawalAdapter: Factory<WithdrawalAdapter> {
        self { WithdrawalAdapter(brandModule: self.brandModule()) }.cached
    }
}
