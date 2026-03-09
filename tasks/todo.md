# 固定支出管理アプリ 実装計画

## 概要
毎月の固定支出を管理するiOSアプリのMVP（フェーズ1）を実装します。

---

## TODO リスト

### 1. プロジェクト基盤設定
- [x] 1.1 フォルダ構造の作成（Models, Views, ViewModels, Services, Utils）
- [x] 1.2 カラーテーマの設定（AccentColor: #10B981 Emerald）
- [x] 1.3 Firebase SDK の追加（Swift Package Manager）
- [x] 1.4 Info.plist の設定（Firebase, Sign in with Apple）

### 2. データモデル作成
- [x] 2.1 Expense モデル（支出項目）
- [x] 2.2 Category モデル（カテゴリ）
- [x] 2.3 PaymentMethod モデル（支払方法）
- [x] 2.4 User モデル

### 3. Firebase サービス層
- [x] 3.1 FirebaseManager（初期化・設定）
- [x] 3.2 AuthService（Firebase Authentication対応）
- [x] 3.3 ExpenseService（Cloud Firestore対応）
- [x] 3.4 CategoryService（カテゴリ管理）

### 4. 認証機能
- [x] 4.1 AuthViewModel
- [x] 4.2 LoginView（ログイン画面）
- [x] 4.3 SignUpView（新規登録画面）
- [x] 4.4 Apple Sign In 実装

### 5. ホーム画面（ダッシュボード）
- [x] 5.1 HomeViewModel
- [x] 5.2 HomeView（メイン画面）
- [x] 5.3 MonthlyTotalCard（今月の合計）
- [x] 5.4 UpcomingPaymentsCard（直近の支払い予定）

### 6. 支出一覧画面
- [x] 6.1 ExpenseListViewModel
- [x] 6.2 ExpenseListView（一覧画面）
- [x] 6.3 ExpenseRowView（支出カード）
- [x] 6.4 カテゴリフィルター機能

### 7. 支出登録・編集画面
- [x] 7.1 ExpenseFormViewModel
- [x] 7.2 ExpenseFormView（登録・編集画面）
- [x] 7.3 サービス名サジェスト機能
- [x] 7.4 カテゴリ選択コンポーネント

### 8. 設定画面
- [x] 8.1 SettingsViewModel
- [x] 8.2 SettingsView
- [x] 8.3 プロフィール表示
- [x] 8.4 ログアウト機能

### 9. ナビゲーション・アプリ統合
- [x] 9.1 MainTabView（タブナビゲーション）
- [x] 9.2 RootView（認証状態管理）
- [x] 9.3 cashlessApp.swift 更新

### 10. UI/UX 調整
- [x] 10.1 ダークモード対応（AccentColorに設定済み）
- [x] 10.2 カテゴリアイコン・カラー設定
- [x] 10.3 ローディング・エラー表示

---

## Firebase 統合（完了）

### 完了した手動作業
- [x] Firebaseプロジェクト「cashless」作成
- [x] iOSアプリ追加（バンドルID: com.hondamanato.cashless）
- [x] GoogleService-Info.plist ダウンロード・追加
- [x] Firebase SDK追加（FirebaseAuth, FirebaseFirestore）
- [x] Authentication 有効化（メール/パスワード）
- [x] Firestore Database 作成

### 実装タスク（完了）
- [x] FirebaseManager.swift 作成
- [x] AuthService.swift 更新（Firebase Authentication対応）
- [x] ExpenseService.swift 更新（Cloud Firestore対応）
- [x] cashlessApp.swift 更新（Firebase初期化）
- [x] HomeViewModel.swift 更新（リアルタイムリスナー対応）
- [x] ExpenseListViewModel.swift 更新（リアルタイムリスナー対応）

---

## Firestoreデータ構造

```
users/{userId}
├── email: string
├── displayName: string?
├── createdAt: timestamp
└── updatedAt: timestamp

users/{userId}/expenses/{expenseId}
├── name: string
├── amount: number
├── categoryId: string
├── paymentDay: number (1-31)
├── paymentMethod: map
│   ├── type: string
│   └── detail: string?
├── contractStartDate: timestamp?
├── renewalDate: timestamp?
├── cancellationNote: string?
├── memo: string?
├── iconName: string?
├── createdAt: timestamp
└── updatedAt: timestamp
```

---

## Firestoreセキュリティルール

Firebase Console > Firestore Database > ルール で以下を設定してください：

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;

      match /expenses/{expenseId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

---

## ファイル構成（最終）

```
cashless/
├── cashlessApp.swift
├── Models/
│   ├── Expense.swift
│   ├── Category.swift
│   ├── PaymentMethod.swift
│   └── User.swift
├── Views/
│   ├── Auth/
│   │   ├── LoginView.swift
│   │   └── SignUpView.swift
│   ├── Home/
│   │   ├── HomeView.swift
│   │   ├── MonthlyTotalCard.swift
│   │   └── UpcomingPaymentsCard.swift
│   ├── Expense/
│   │   ├── ExpenseListView.swift
│   │   ├── ExpenseRowView.swift
│   │   └── ExpenseFormView.swift
│   ├── Settings/
│   │   └── SettingsView.swift
│   ├── Components/
│   │   └── ServiceSearchView.swift
│   ├── MainTabView.swift
│   └── RootView.swift
├── ViewModels/
│   ├── AuthViewModel.swift
│   ├── HomeViewModel.swift
│   ├── ExpenseListViewModel.swift
│   ├── ExpenseFormViewModel.swift
│   └── SettingsViewModel.swift
├── Services/
│   ├── FirebaseManager.swift  ← 新規追加
│   ├── AuthService.swift      ← Firebase Auth対応
│   ├── ExpenseService.swift   ← Firestore対応
│   └── CategoryService.swift
└── Utils/
    ├── Theme.swift
    ├── ServiceData.swift
    └── Extensions.swift
```

---

## 検証方法

1. アプリをビルド・実行
2. 新規アカウント作成（メール/パスワード）
3. 支出を追加
4. Firebase Console > Firestore でデータ確認
5. ログアウト → 再ログインでデータが保持されていることを確認

---

## レビュー

### Firebase統合 実装内容の概要

**フェーズ2 Firebase統合が完了しました。**

#### 変更ファイル一覧

| ファイル | 変更内容 |
|---------|---------|
| `Services/FirebaseManager.swift` | 新規作成 - Firebase初期化 |
| `Services/AuthService.swift` | Firebase Authentication対応（メール/パスワード、Apple Sign In） |
| `Services/ExpenseService.swift` | Cloud Firestore対応（リアルタイムリスナー、CRUD操作） |
| `cashlessApp.swift` | Firebase初期化呼び出し追加 |
| `ViewModels/HomeViewModel.swift` | リアルタイムリスナー対応 |
| `ViewModels/ExpenseListViewModel.swift` | リアルタイムリスナー対応 |

#### 主な変更点

1. **認証機能（AuthService.swift）**
   - Firebase Authenticationに完全移行
   - 認証状態リスナーで自動的にログイン状態を管理
   - ユーザー情報をFirestoreに保存
   - Apple Sign Inもfirebase連携

2. **データ管理（ExpenseService.swift）**
   - UserDefaultsからCloud Firestoreに移行
   - リアルタイムリスナーでデータ自動同期
   - ユーザーごとにサブコレクションでデータ分離

3. **アプリ初期化（cashlessApp.swift）**
   - アプリ起動時にFirebase初期化

4. **ViewModel更新**
   - Combineを使用してExpenseServiceの変更を監視
   - リアルタイムでUIを更新

#### 注意事項

- Firebase Consoleでセキュリティルールを必ず設定してください
- 既存のUserDefaultsデータはFirestoreに移行されません（新規データから開始）

---

## 進捗状況
開始日: 2026/03/09
MVP完了日: 2026/03/09
Firebase統合完了日: 2026/03/09
現在のフェーズ: Firebase統合完了

---

## ビルドエラー修正（2026/03/09）

### 修正内容

| ファイル | 修正内容 |
|---------|---------|
| `Services/CategoryService.swift` | ✅ `import Combine` を追加 |
| `Services/ExpenseService.swift` | ✅ `import Combine` を追加 |
| `ViewModels/AuthViewModel.swift` | ✅ `import Combine` を追加 |

### 概要
`@Published` プロパティラッパーと `ObservableObject` プロトコルは `Combine` フレームワークで定義されているため、`import Combine` を追加しました。

これにより以下のエラーが解消されます：
- "Type 'ExpenseService' does not conform to protocol 'ObservableObject'"
- "Type 'AuthViewModel' does not conform to protocol 'ObservableObject'"
- "Static subscript 'subscript(_enclosingInstance:wrapped:storage:)' is not available due to missing import of defining module 'Combine'"
- "Initializer 'init(wrappedValue:)' is not available due to missing import of defining module 'Combine'"

### 検証
Xcodeでビルド（Cmd+B）を実行してエラーが解消されたことを確認してください。

---

## ビルドエラー修正 追加修正（2026/03/09）

### 修正内容

| ファイル | 修正内容 |
|---------|---------|
| `Services/AuthService.swift` | ✅ `import Combine` を追加 |
| `ViewModels/SettingsViewModel.swift` | ✅ `import Combine` を追加 |

### 概要
前回の修正で漏れていた2つのファイルに `import Combine` を追加しました。`@Published` と `ObservableObject` を使用しているファイルすべてに `Combine` フレームワークのインポートが必要です。

### 修正完了ファイル一覧（全6ファイル）

| ファイル | 状態 |
|---------|------|
| `Services/CategoryService.swift` | ✅ 修正済み |
| `Services/ExpenseService.swift` | ✅ 修正済み |
| `Services/AuthService.swift` | ✅ 修正済み |
| `ViewModels/AuthViewModel.swift` | ✅ 修正済み |
| `ViewModels/ExpenseFormViewModel.swift` | ✅ 修正済み |
| `ViewModels/SettingsViewModel.swift` | ✅ 修正済み |

### 検証
Xcodeでビルド（Cmd+B）を実行してエラーが解消されたことを確認してください。

---

## 白い画面問題の修正（2026/03/09）

### 問題
アプリ起動時に画面が白いまま何も表示されない。

### 原因
`RootView.swift` で `@StateObject` を使ってシングルトン（`AuthService.shared`）を参照していたことが問題でした。`@StateObject` は新しいインスタンスを作成・管理するために使用されますが、既存のシングルトンを渡すと初期化のタイミングで問題が発生する可能性があります。

### 修正内容

| ファイル | 修正内容 |
|---------|---------|
| `cashlessApp.swift` | ✅ `@StateObject` でAuthServiceを保持し、`.environmentObject()` でRootViewに渡す |
| `Views/RootView.swift` | ✅ `@StateObject` を `@EnvironmentObject` に変更 |

### 変更の詳細

**cashlessApp.swift:**
- `@StateObject private var authService: AuthService` を追加
- `init()` 内で Firebase初期化後に `_authService = StateObject(wrappedValue: AuthService.shared)` で初期化
- `RootView().environmentObject(authService)` で環境オブジェクトとして渡す

**RootView.swift:**
- `@StateObject private var authService = AuthService.shared` を削除
- `@EnvironmentObject var authService: AuthService` に変更
- Previewにも `.environmentObject(AuthService.shared)` を追加

### 検証方法
1. Xcodeでビルド（Cmd+B）
2. シミュレータまたは実機でアプリを実行
3. LoginViewが正常に表示されることを確認
