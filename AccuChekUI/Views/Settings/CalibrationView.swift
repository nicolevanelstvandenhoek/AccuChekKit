import LoopKit
import LoopKitUI
import SwiftUI

struct CalibrationView: View {
    @EnvironmentObject private var displayGlucosePreference: DisplayGlucosePreference
    @ObservedObject var viewModel: CalibrationViewModel

    var isMgDl: Bool {
        displayGlucosePreference.unit == .milligramsPerDeciliter
    }

    var body: some View {
        elaraBody.elaraListBackground()
    }

    @ViewBuilder private var elaraBody: some View {
        VStack {
            List {
                Group {
                    Section {
                        Button(action: { withAnimation { viewModel.isEditting.toggle() } }) {
                            HStack(alignment: .bottom) {
                                Text("Glucose level", comment: "label glucose")
                                    .foregroundColor(viewModel.isEditting ? .blue : .primary)
                                Spacer()
                                Text(formatGlucose(viewModel.glucose))
                                    .foregroundColor(viewModel.isEditting ? .blue : .secondary)
                            }
                        }
                        .disabled(viewModel.isLoading)
                        .buttonStyle(.plain)

                        if viewModel.isEditting {
                            Picker(selection: $viewModel.glucose) {
                                ForEach(isMgDl ? viewModel.allowedGlucoseValuesMgDl : viewModel.allowedGlucoseValuesMmolL, id: \.self) { item in
                                    Text(formatGlucose(item))
                                }
                            } label: { EmptyView() }
                        }
                    }
                }
                .elaraRows()
            }
            .elaraListBackground()
            .listStyle(InsetGroupedListStyle())

            Spacer()
            if viewModel.isError {
                Text("Calibration failed. Consult logs to find why", comment: "calibration error")
                    .foregroundStyle(.pink)
            }
            Button(action: viewModel.calibrate) {
                if viewModel.isLoading {
                    ActivityIndicator(isAnimating: .constant(true), style: .medium)
                } else {
                    Text("Calibrate Sensor", comment: "calibration")
                }
            }
            .buttonStyle(ActionButtonStyle())
            .padding([.bottom, .horizontal])
            .disabled(viewModel.isLoading)
        }
    }

    private func formatGlucose(_ value: UInt16) -> String {
        let quantity = LoopQuantity(
            unit: isMgDl ? .milligramsPerDeciliter : .millimolesPerLiter,
            doubleValue: isMgDl ? Double(value) : Double(value) / 10
        )
        return displayGlucosePreference.format(quantity)
    }
}
