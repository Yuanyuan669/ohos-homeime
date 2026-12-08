import { KeyStyle } from '../common/StyleConfiguration'
import { FcitxTheme } from '../common/FcitxTheme'
import { InputHandler } from '../model/KeyboardController'
import inputMethodEngine from '@ohos.inputMethodEngine'

// 编辑态：方向键移动光标、选区、剪贴板与删除
@Component
export struct EditMenu {
  @Link inputStyle: KeyStyle
  @StorageLink("themeMode") themeMode: string = 'light'

  private doAction(action: number): void {
    const handler = InputHandler.getInstance()
    switch (action) {
      case 1:
        handler.moveCursor(inputMethodEngine.Direction.CURSOR_LEFT)
        break
      case 2:
        handler.moveCursor(inputMethodEngine.Direction.CURSOR_UP)
        break
      case 3:
        handler.moveCursor(inputMethodEngine.Direction.CURSOR_DOWN)
        break
      case 4:
        handler.moveCursor(inputMethodEngine.Direction.CURSOR_RIGHT)
        break
      case 5:
        handler.selectByMovement(inputMethodEngine.Direction.CURSOR_LEFT)
        break
      case 6:
        handler.selectByMovement(inputMethodEngine.Direction.CURSOR_RIGHT)
        break
      case 7:
        handler.moveCursorToBegin()
        break
      case 8:
        handler.moveCursorToEnd()
        break
      case 9:
        handler.sendExtendAction(inputMethodEngine.ExtendAction.SELECT_ALL)
        break
      case 10:
        handler.sendExtendAction(inputMethodEngine.ExtendAction.COPY)
        break
      case 11:
        handler.sendExtendAction(inputMethodEngine.ExtendAction.CUT)
        break
      case 12:
        handler.sendExtendAction(inputMethodEngine.ExtendAction.PASTE)
        break
      case 13:
        handler.deleteForward(1)
        break
      case 14:
        handler.insertText(' ')
        break
      case 15:
        AppStorage.setOrCreate('isEditMode', false)
        break
      default:
        break
    }
  }

  @Builder
  private editKey(label: string, action: number) {
    Text(label)
      .fontSize(15)
      .fontColor(FcitxTheme.textPrimary(this.themeMode))
      .textAlign(TextAlign.Center)
      .height(this.inputStyle.basicButtonHeight)
      .layoutWeight(1)
      .backgroundColor(FcitxTheme.letterKeyBg(this.themeMode))
      .borderRadius(10)
      .margin({ left: 3, right: 3 })
      .onClick(() => {
        this.doAction(action)
      })
  }

  build() {
    Column({ space: 8 }) {
      Row() {
        Text('编辑')
          .fontSize(16)
          .fontColor(FcitxTheme.textPrimary(this.themeMode))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
        Text('关闭')
          .fontSize(13)
          .fontColor(FcitxTheme.textSecondary(this.themeMode))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor(FcitxTheme.functionKeyBg(this.themeMode))
          .borderRadius(8)
          .onClick(() => {
            AppStorage.setOrCreate('isEditMode', false)
          })
      }
      .width('100%')
      .height(36)
      .padding({ left: 4, right: 4 })

      Row() {
        this.editKey('←', 1)
        this.editKey('↑', 2)
        this.editKey('↓', 3)
        this.editKey('→', 4)
      }
      .width('100%')

      Row() {
        this.editKey('选左', 5)
        this.editKey('选右', 6)
        this.editKey('行首', 7)
        this.editKey('行尾', 8)
      }
      .width('100%')

      Row() {
        this.editKey('全选', 9)
        this.editKey('复制', 10)
        this.editKey('剪切', 11)
        this.editKey('粘贴', 12)
      }
      .width('100%')

      Row() {
        this.editKey('删除', 13)
        this.editKey('空格', 14)
        this.editKey('关闭', 15)
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding({ left: 10, right: 10, top: 8, bottom: 12 })
    .backgroundColor(FcitxTheme.panelBg(this.themeMode))
  }
}
