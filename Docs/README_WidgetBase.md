# M08-002-004 — WidgetBase RC2

## Mục tiêu RC2

RC2 hoàn thiện khả năng chẩn đoán trước khi Freeze `WidgetBase`.

Hai thay đổi chính:

1. Tách nguyên nhân thay đổi khỏi kết quả render.
2. Chuẩn hóa owner thành UID thay vì mang nghĩa array index.

## Mutation và Render

RC1 dùng một trường change reason; sau `Update()` lý do bị ghi đè thành `RENDERED`.

RC2 tách thành:

```cpp
LastMutationReason()
LastMutationReasonText()

LastRenderResult()
LastRenderResultText()
```

Ví dụ:

```text
mutation=POSITION
render=SUCCESS
```

`Render()` không ghi đè mutation gần nhất.

## Owner UID

API chính:

```cpp
AttachOwnerUid(uid)
DetachOwnerUid()
OwnerUid()
HasOwner()
```

UID vẫn dùng kiểu `int` trong commit này, nhưng không được hiểu là vị trí trong mảng.

Các alias RC1 được giữ để tránh phá tương thích:

```cpp
AttachOwnerSection()
DetachOwnerSection()
OwnerSectionId()
HasOwnerSection()
```

## Render result

Các giá trị:

- `NONE`
- `SUCCESS`
- `SKIPPED`
- `FAILED`

`Update()` khi không dirty trả về thành công và đặt render result thành `SKIPPED`.

## Revision semantics

Không thay đổi so với RC1:

- Layout/structure mutation làm tăng revision.
- State-only mutation không tăng revision.
- Render không tăng revision.

## Compile và Runtime

Compile:

1. `Test_M08_002_004_WidgetBase_RC2.mq5`
2. `NOAT_WidgetBaseSandbox_RC2.mq5`

Expected log:

```text
MUTATION/RENDER PASS mutation=POSITION render=SUCCESS
STRESS PASS ... mutation=STATE_DIRTY render=SUCCESS
WIDGETBASE SANDBOX ONLINE
```

## Trạng thái

- Source: READY
- Compile: WAITING METAEDITOR
- Runtime: WAITING MT5
- Freeze: NO
