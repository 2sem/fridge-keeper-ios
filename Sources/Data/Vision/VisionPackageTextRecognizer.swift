import Domain
import Foundation
import ImageIO
import Vision

/// 기기 안의 Vision 글자 인식으로 포장지 사진을 읽어요. 사진은 밖으로 보내지 않아요.
public struct VisionPackageTextRecognizer: PackageTextRecognizer {
    public init() {}

    public func lines(in imageData: Data) async throws -> [String] {
        try await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["ko-KR", "en-US"]
            request.usesLanguageCorrection = false
            let handler = VNImageRequestHandler(data: imageData, orientation: Self.orientation(of: imageData))
            try handler.perform([request])
            // 위에서 아래로 읽어야 "소비기한" 다음 줄의 날짜를 알아볼 수 있어요.
            return (request.results ?? [])
                .sorted { $0.boundingBox.midY > $1.boundingBox.midY }
                .compactMap { $0.topCandidates(1).first?.string }
        }.value
    }

    /// 카메라 사진은 옆으로 눕혀 저장되는 경우가 많아서, 사진에 적힌 방향대로 읽어요.
    private static func orientation(of data: Data) -> CGImagePropertyOrientation {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let raw = properties[kCGImagePropertyOrientation] as? UInt32,
              let orientation = CGImagePropertyOrientation(rawValue: raw) else { return .up }
        return orientation
    }
}
