import Foundation
import ComposableArchitecture

public enum PinPremiumAlertAction {
    case learnAboutPremiumClubButtonTapped
}

extension AlertState where Action == PinPremiumAlertAction {
    public static let premiumLocked = AlertState {
        TextState(.alertPremiumClubPinnedScheduleTitle)
    } actions: {
        ButtonState(action: .send(.learnAboutPremiumClubButtonTapped)) {
            TextState(.alertPremiumClubPinnedScheduleButton)
        }
        
        ButtonState(role: .cancel) {
            TextState(.alertPremiumClubPinnedScheduleCancel)
        }
    } message: {
        TextState(.alertPremiumClubPinnedScheduleMessage)
    }
}
