import { KeyStyle } from '../common/StyleConfiguration'
import { FcitxTheme } from '../common/FcitxTheme'
import { InputHandler } from '../model/KeyboardController'

@Component
export struct PinYinView {
  @Link inputStyle: KeyStyle
  @Link menuType: number
  @StorageLink("pinyin") pinyin: string = ""
  @StorageLink("isChinese") isChinese: boolean = true
  @StorageLink("isNineKey") isNineKey: boolean = false
  @StorageLink("themeMode") themeMode: string = 'light'
  @StorageLink("isEditMode") isEditMode: boolean = false
  @StorageLink("cursorSliding") cursorSliding: boolean = false

  private modeLabel(): string {
    if (!this.isChinese) {
      return 'English'
    }
    return this.isNineKey ? '拼音 · 九键' : '拼音 · 全键'
  }

  private isIdle(): boolean {
    return this.pinyin.length <= 0 && !this.cursorSliding
  }

  private doBarAction(action: number): void {
    switch (action) {
      case 1:
        AppStorage.setOrCreate('isEditMode', true)
        break
      case 2:
        AppStorage.setOrCreate('isKeySet', true)
        break
      case 3:
        this.menuType = 4
        break
      case 4:
        InputHandler.getInstance().hideKeyboardSelf()
        break
      default:
        break
    }
  }

  @Builder
  private barIcon(icon: Resource, action: number) {
    Row() {
      Image(icon)
        .width(18)
        .height(18)
        .fillColor(FcitxTheme.textSecondary(this.themeMode))
    }
    .width(36)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.doBarAction(action)
    })
  }

  build() {
    Column() {
      if (this.isIdle()) {
        Row() {
          Blank()
          this.barIcon($r('app.media.ic_edit'), 1)
          this.barIcon($r('app.media.ic_settings'), 2)
          this.barIcon($r('app.media.ic_emoji_smile'), 3)

          Column()
            .width(1)
            .height(12)
            .backgroundColor(FcitxTheme.subtleDivider(this.themeMode))
            .margin({ left: 2, right: 2 })

          this.barIcon($r('app.media.ic_arrow_down'), 4)
        }
        .width('100%')
        .height('100%')
        .padding({ left: 8, right: 8 })
      } else {
        Row() {
          Row({ space: 6 }) {
            Text(this.cursorSliding ? '← 移动光标 →' : this.pinyin)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.cursorSliding ? '#1e5fd6' : FcitxTheme.textPrimary(this.themeMode))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.pinyin.length > 0 && !this.cursorSliding ? this.modeLabel() : '')
              .fontSize(11)
              .fontColor(FcitxTheme.textSecondary(this.themeMode))
          }
          .layoutWeight(1)
          .margin({ left: 6 })
          .alignItems(VerticalAlign.Center)

          Row() {
            Button('编辑', { type: ButtonType.Capsule, stateEffect: true })
              .fontSize(11)
              .fontColor(this.isEditMode ? '#1e5fd6' : FcitxTheme.textSecondary(this.themeMode))
              .backgroundColor(this.isEditMode ? '#dbe9ff' : FcitxTheme.functionKeyBg(this.themeMode))
              .height(26)
              .padding({ left: 10, right: 10 })
              .margin({ right: 4 })
              .onClick(() => {
                AppStorage.setOrCreate('isEditMode', true)
              })

            Button('设置', { type: ButtonType.Capsule, stateEffect: true })
              .fontSize(11)
              .fontColor(FcitxTheme.textSecondary(this.themeMode))
              .backgroundColor(FcitxTheme.functionKeyBg(this.themeMode))
              .height(26)
              .padding({ left: 10, right: 10 })
              .margin({ right: 4 })
              .onClick(() => {
                AppStorage.setOrCreate('isKeySet', true)
              })

            Row() {
              Image($r('app.media.ic_emoji_smile'))
                .width(this.inputStyle.featurePicSize)
                .height(this.inputStyle.featurePicSize)
                .fillColor(FcitxTheme.textSecondary(this.themeMode))
            }
            .width(40)
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.menuType = 4
            })
          }
          .width(190)
          .height('100%')
          .justifyContent(FlexAlign.Start)
          .alignItems(VerticalAlign.Center)
          .margin({ right: 2 })

          Column()
            .width(1)
            .height('44%')
            .backgroundColor(FcitxTheme.subtleDivider(this.themeMode))
            .margin({ left: 2, right: 2 })

          Row() {
            Image($r('app.media.ic_arrow_down'))
              .width(this.inputStyle.featurePicSize)
              .height(this.inputStyle.featurePicSize)
              .fillColor(FcitxTheme.textSecondary(this.themeMode))
          }
          .width(40)
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            InputHandler.getInstance().hideKeyboardSelf()
          })
        }
        .width('100%')
        .height('100%')
        .padding({ left: 8, right: 8 })
        .alignItems(VerticalAlign.Center)
      }
    }
    .width('100%')
    .height(this.isIdle() ? 24 : this.inputStyle.pinyinBarHeight)
    .backgroundColor(FcitxTheme.toolbarBg(this.themeMode))
    .borderWidth({ bottom: 0.6 })
    .borderColor(FcitxTheme.subtleDivider(this.themeMode))
  }
}
