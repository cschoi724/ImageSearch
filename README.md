# ImageSearch

카카오 이미지 검색 API를 이용해 이미지를 조회하고,  
북마크한 이미지를 함께 관리하는 iOS 앱입니다.

---

## 1. 목표 및 주요 기능

이 앱의 목표는 **단일 화면에서 검색 결과와 북마크 목록을 함께 관리**할 수 있는 간단한 이미지 뷰어를 만드는 것입니다.

- 단일 화면에서 검색어 입력, 검색 결과, 북마크 목록을 탭 전환으로 확인
- 카카오 이미지 검색 API를 이용한 이미지 검색
- 스크롤 하단 도달 시 다음 페이지를 요청하는 페이징 처리
- 이미지 단위 북마크 추가 / 해제
- 북마크 전용 탭에서 저장된 이미지 목록 조회
- 검색어가 입력된 경우, 북마크 탭에서도 검색어로 필터링
- 네트워크 에러 및 API 에러 메시지 표시

---

## 2. 개발 의도 및 고려사항

이 앱은 실제 서비스로 확장하기 쉬운 구조를 목표로 했습니다.  
기능이 단순하더라도 **레이어 분리와 의존성 방향**을 명확히 두고 구현했습니다.

- **개발 방향**
  - 검색과 북마크를 같은 화면에서 탭으로 전환하며 사용할 수 있도록 구성
  - 테스트 가능한 구조를 위해 UseCase / Repository / DataSource 계층 분리
  - 네트워크 레이어를 `NetworkClient` 프로토콜로 추상화하여, Alamofire 외 구현으로 교체 가능하게 설계
  - 북마크는 CoreData 로컬 저장소를 사용해 앱 재실행 후에도 상태 유지

- **사용한 주요 기술**
  - Swift, SwiftUI
  - Swift Concurrency (async/await)
  - Alamofire 를 감싼 `NetworkClient` 추상화
  - Kingfisher 기반 이미지 로딩 및 캐싱
  - CoreData 기반 북마크 영속 저장
  - XCTest 기반 유닛 테스트

- **발생할 수 있는 문제점 및 제약**
  - 카카오 이미지 검색 API의 내부 검색 로직을 그대로 복제할 수 없기 때문에,  
    북마크 검색은 **저장된 메타데이터 기반 로컬 필터링**으로 동작합니다.  
    같은 검색어라도 API 검색 결과와 북마크 검색 결과가 완전히 일치하지 않을 수 있습니다.
  - HTTP 이미지 도메인에 대해 ATS 예외를 설정했습니다.  
    실제 서비스에서는 보안 정책을 더 엄격히 검토하고, 필요한 도메인만 허용하는 식으로 제한하는 추가 작업이 필요합니다.
  - 현재는 단일 디바이스, 단일 사용자 시나리오만 가정하고 있어, 동기화나 대규모 데이터 마이그레이션이 필요한 경우에는 추가 설계가 필요합니다.

---

## 3. 아키텍처 개요

### 레이어 구조

- **Feature (Presentation)**
  - View: `SearchView`, `SearchImageListView`, `BookmarkListView`, `SearchImageRowView`, `ErrorMessageView` 등
  - ViewModel: `SearchViewModel` (TCA 스타일의 `State / Action / Environment` 기반 단방향 흐름)

- **Domain**
  - Entity: `ImageItem`, `PageInfo`, `SearchImagesResult` 등
  - Repository 인터페이스
  - UseCase  
    - `SearchImagesUseCase`  
    - `LoadBookmarksUseCase`  
    - `ToggleBookmarkUseCase`

- **Data**
  - Kakao API DTO 및 요청 모델
  - Network 레이어: `NetworkClient`, `AlamofireNetworkClient`, `NetworkError`, `KakaoAPIError`
  - RemoteDataSource: `SearchImageRemoteDataSource`
  - LocalDataSource: `BookmarkLocalDataSource` (CoreData 기반 구현)
  - Repository 구현  
    - `DefaultSearchImageRepository`  
    - `DefaultBookmarkImageRepository`
  - Persistence: `CoreDataStack`, `ImageItemEntity`

- **App**
  - `AppDIContainer`에서 모든 의존성 조립
  - SwiftUI App entry 에서 ViewModel 을 주입하여 화면 구성

**의존성 방향**

`Feature → Domain`  
`Data → Domain`  
`App → Feature, Domain, Data`

---

## 4. 검색 / 북마크 동작 방식

### 검색 결과

- 사용자가 검색어를 입력하면, 1초 디바운스 후 `SearchImagesUseCase`를 통해  
  카카오 이미지 검색 API를 호출합니다.
- 서버에서 검색어 기반으로 결과를 내려주며, 클라이언트는 이를 그대로 리스트에 표시합니다.
- 응답에 포함된 `PageInfo` 를 사용하여 스크롤 하단 도달 시 다음 페이지를 요청합니다.

### 북마크 저장 및 조회

- 사용자가 특정 이미지를 북마크하면 `ToggleBookmarkUseCase`가 호출됩니다.
- 내부적으로 `DefaultBookmarkImageRepository` → `CoreDataBookmarkLocalDataSource` → `CoreDataStack` 순으로  
  `ImageItemEntity` 로컬 저장소에 데이터를 저장하거나 삭제합니다.
- 북마크 탭에서는 CoreData 에 저장된 모든 북마크 이미지를 조회하여 화면에 표시합니다.

### 북마크 검색 기준

요구사항에 따라, **검색어가 입력된 상태에서는 북마크된 자료 안에서도 검색어로 필터링**합니다.

- 검색어는 서버(API)와 로컬(북마크)에서 동일한 문자열을 사용하지만, 검색 기준은 서로 다를 수 있습니다.
- 북마크 검색은 API 서버가 아닌, 이미 저장된 `ImageItem` 의 메타데이터를 사용하는 로컬 필터입니다.
- 예를 들어 다음과 같은 필드를 기준으로 필터링합니다.
  - `displaySiteName`
  - `collection`
  - `docUrl`
  - `imageUrl`
  - `thumbnailUrl`
- 위 문자열들을 소문자로 변환한 뒤, 검색어를 포함하는지 여부로 필터링합니다.  
  이 때문에 같은 검색어라도 API 검색 결과와 북마크 검색 결과가 완전히 일치하지 않을 수 있습니다.

---

## 5. 네트워크 / 데이터 흐름

1. **NetworkClient / AlamofireNetworkClient**
   - 공통 인터페이스 `NetworkClient` 를 통해 모든 네트워크 요청을 수행합니다.
   - Alamofire 기반 구현체에서 `requestData` 메서드로 `URLRequest` 를 실행하고,
     HTTP 상태 코드 및 에러를 `NetworkError` / `KakaoAPIError` 로 변환합니다.

2. **RemoteDataSource (`SearchImageRemoteDataSource`)**
   - Kakao 이미지 검색 API 요청/응답을 담당합니다.
   - 성공 응답을 `SearchImagesResult`(이미지 목록 + 페이지 정보)로 매핑합니다.

3. **LocalDataSource (`CoreDataBookmarkLocalDataSource`)**
   - `ImageItemEntity` 를 이용해 북마크 데이터를 CoreData 에 저장/조회/삭제합니다.
   - in-memory 스토어를 사용한 유닛 테스트로 기본 동작을 검증했습니다.

4. **Repository**
   - `DefaultSearchImageRepository`  
     - RemoteDataSource 에 검색을 위임하고, 결과를 도메인 모델로 반환합니다.
   - `DefaultBookmarkImageRepository`  
     - LocalDataSource 를 감싸 북마크 저장/조회/삭제/체크 기능을 제공합니다.

5. **UseCase → ViewModel → View**
   - `SearchImagesUseCase` / `LoadBookmarksUseCase` / `ToggleBookmarkUseCase` 가
     Repository 와 통신하며 도메인 로직을 수행합니다.
   - `SearchViewModel` 은 상태를 관리하고, 액션에 따라 UseCase 를 호출한 뒤 결과를 반영합니다.
   - View 는 ViewModel 의 상태만 구독하고, 사용자 입력을 액션으로 전달합니다.

---
