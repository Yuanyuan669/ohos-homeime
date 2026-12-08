/*
 * Copyright (c) 2022 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
// import { keySourceListData, numberSourceListData, symbolSourceListData, keySourceListType, sourceListType,
//   keyNineChinaType, keyNineChinaData, chineseSourceListData
// } from '../model/KeyboardKeyData'


// import { keySourceListData, numberSourceListData, symbolSourceListData, keySourceListType, sourceListType,
//   keyNineChinaType, keyNineChinaData, chineseSourceListData
// } from ''
import { DownMenu } from '../components/DownMenu'
import { SelectText } from '../components/SelectText'
import { keyMenu } from '../components/KeyMenu'
import { NumberMenu } from '../components/NumberMenu'
import { SymbolMenu } from '../components/SymbolMenu'
import { ChineseKeyMenu } from '../components/ChineseKeyMenu'
import { NineKeyMenu } from '../components/NineKeyMenu'
import { PinYinView } from '../components/PinYinView'
import { KeySetView } from '../components/KeySetView'
import { EditMenu } from '../components/EditMenu'
import { EmojiMenu } from '../components/EmojiMenu'
import { CandidateCard } from '../components/CandidateCard'

import deviceInfo from '@ohos.deviceInfo'
import common from '@ohos.app.ability.common';
import preferences from '@ohos.data.preferences';
import { BusinessError } from '@ohos.base'
import ConfigurationConstant from '@ohos.app.ability.ConfigurationConstant'
import { InputHandler, keyboardController } from '../model/KeyboardController'
import { KeyStyle, StyleConfiguration } from '../common/StyleConfiguration'
import { FcitxTheme } from '../common/FcitxTheme'
import {
  chineseSourceListData,
  keySourceListData,
  keySourceListType,
  numberSourceListData,
  sourceListType, symbolSourceListData } from '../model/KeyboardKeyData'

let deviceType = deviceInfo.deviceType
let TAG: string = 'index->'

@Entry
@Component
struct Index {
  private chineseKeyList: keySourceListType[]= chineseSourceListData
  private keyList: keySourceListType[]= keySourceListData
  private numberList: sourceListType[]= numberSourceListData
  private symbolList: sourceListType[]= symbolSourceListData
  @State @Watch('onPanelFlagsChanged') menuType: number= 3
  @StorageLink("pinyin") @Watch('onPinyinChanged') pinyin: string = ""

  @StorageLink("isMoreText") @Watch('onMoreTextChanged') isMoreText: boolean = false
  @StorageLink('isChinese') isChinese: boolean =  true
  @StorageLink('isNineKey') isNineKey: boolean =  false
  @StorageLink("isKeySet") @Watch('onPanelFlagsChanged') isKeySet: boolean = false
  @StorageLink('isEditMode') @Watch('onPanelFlagsChanged') isEditMode: boolean = false
  @StorageLink('cursorStep') cursorStep: number = 18
  @StorageLink('isLandscape') @Watch('change') isLandscape: boolean = false
  @StorageLink('isRkDevice') isRkDevice: boolean = false;
  @StorageLink('themeMode') themeMode: string = 'light'
  @StorageLink('inputStyle')  inputStyle: KeyStyle = StyleConfiguration.getInputStyle(this.isLandscape, this.isRkDevice, deviceType);
  @State private colorModeWatchTimer: number = -1
  @State private rootWidth: number = 432
  @State private isWide: boolean = false

  aboutToAppear(): void {
    AppStorage.setOrCreate('isChinese', true)
    this.isChinese = true
    this.menuType = 3
    AppStorage.setOrCreate('themeMode', AppStorage.get<string>('themeMode') ?? 'light')
    AppStorage.setOrCreate('systemDarkMode', AppStorage.get<boolean>('systemDarkMode') ?? false)
    AppStorage.setOrCreate('isNineKey', AppStorage.get<boolean>('isNineKey') ?? false)
    AppStorage.setOrCreate('isNineKeyBack', AppStorage.get<boolean>('isNineKeyBack') ?? false)
    AppStorage.setOrCreate('isEditMode', false)
    this.isEditMode = false
    try {
      const prefsCtx = getContext(this) as common.UIAbilityContext
      const prefs = preferences.getPreferencesSync(prefsCtx, { name: 'homeime' })
      const nine = prefs.getSync('isNineKey', false) as boolean
      AppStorage.setOrCreate('isNineKey', nine)
      const step = prefs.getSync('cursorStep', 18) as number
      this.cursorStep = step
      AppStorage.setOrCreate('cursorStep', step)
    } catch (e) {
    }
    this.syncSystemDarkMode()
    if (this.colorModeWatchTimer < 0) {
      this.colorModeWatchTimer = setInterval(() => {
        this.syncSystemDarkMode()
      }, 1200)
    }
    this.updatePanelLayout()
    this.initRawDict()
  }

  aboutToDisappear(): void {
    if (this.colorModeWatchTimer >= 0) {
      clearInterval(this.colorModeWatchTimer)
      this.colorModeWatchTimer = -1
    }
  }

  onBackPress(): boolean{
    InputHandler.getInstance().addLog('onBackPress');
    InputHandler.getInstance().destroyPinyin();
    InputHandler.getInstance().hideKeyboardSelf();
    return true;
  }

  change() {
    AppStorage.set<KeyStyle>('inputStyle', StyleConfiguration.getInputStyle(this.isLandscape, this.isRkDevice, deviceType))
  }

  onMoreTextChanged(): void {
    if (this.isMoreText) {
      AppStorage.setOrCreate('isKeySet', false)
      AppStorage.setOrCreate('isEditMode', false)
    }
    this.updatePanelLayout()
  }

  onPinyinChanged(): void {
    if (this.pinyin.length === 0 && this.isMoreText) {
      AppStorage.setOrCreate('isMoreText', false)
    }
    this.updatePanelLayout()
  }

  private initRawDict() {
    try {
      InputHandler.getInstance().addLog('getRawFd');
      const context = getContext(this) as common.UIAbilityContext;
      context.resourceManager.getRawFd("dict_pinyin.dat").then(value => {
        InputHandler.getInstance().initPinyin(value, context.filesDir);
      }).catch((error: BusinessError) => {
      });
    } catch (error) {
    }
  }

  private syncSystemDarkMode(): void {
    try {
      const hostContext = getContext(this) as common.UIAbilityContext
      const colorModeValue = Number(hostContext.config?.colorMode ?? -1)
      const isDark = colorModeValue === ConfigurationConstant.ColorMode.COLOR_MODE_DARK
      AppStorage.setOrCreate('systemDarkMode', isDark)
    } catch (_) {
    }
  }

  private bodyHeight(): number {
    return 4 * (this.isWide ? 58 : 54)
  }

  private panelContentVp(): number {
    if (this.isKeySet || this.isEditMode || this.menuType === 4) {
      return 286
    }
    const toolbar = this.pinyin.length <= 0 ? 24 : 36
    const second = this.menuType === 3 ? (this.pinyin.length > 0 && !this.isMoreText ? 30 : 0) : 36
    return toolbar + second + this.bodyHeight() + 4
  }

  private contentHeight(): number {
    return this.panelContentVp()
  }

  private updatePanelLayout(): void {
    keyboardController.setPanelContentHeight(this.panelContentVp(), this.isMoreText ? 120 : 0)
  }

  onPanelFlagsChanged(): void {
    this.updatePanelLayout()
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Row() {
      }
      .width('100%')
      .height((this.isKeySet || this.isEditMode) ? 0 : Math.max(0, (this.isWide ? 296 : 272) - this.contentHeight()))
      .onClick(() => {
        InputHandler.getInstance().hideKeyboardSelf()
      })

      Column() {
        Column() {
          if (this.isKeySet === true) {
            KeySetView({ inputStyle: $inputStyle })
          } else if (this.isEditMode === true) {
            EditMenu({ inputStyle: $inputStyle })
          } else if (this.menuType === 4) {
            EmojiMenu({ menuType: $menuType, inputStyle: $inputStyle })
          } else {
            PinYinView({ inputStyle: $inputStyle, menuType: $menuType })
            if(this.menuType === 3 && !this.isMoreText) {
              SelectText({ inputStyle: $inputStyle, compact: this.isWide })
            } else if (this.menuType !== 3) {
              DownMenu({ inputStyle: $inputStyle })
            }
            if (!this.isKeySet && !this.isEditMode) {
              Column() {
                if (this.isNineKey && this.menuType === 3) {
                  NineKeyMenu({ menuType: $menuType, inputStyle: $inputStyle })
                } else if (this.menuType === 0) {
                  keyMenu({ keyList: this.keyList, menuType: $menuType, inputStyle: $inputStyle })
                } else if (this.menuType === 1) {
                  NumberMenu({ numberList: this.numberList, menuType: $menuType, inputStyle: $inputStyle })
                } else if (this.menuType === 2) {
                  SymbolMenu({ symbolList: this.symbolList, menuType: $menuType, inputStyle: $inputStyle })
                } else {
                  ChineseKeyMenu({ keyList: this.chineseKeyList, menuType: $menuType,
                    inputStyle: $inputStyle
                  })
                }
              }.width('100%')
              .height(this.bodyHeight())
              .backgroundColor(FcitxTheme.panelBg(this.themeMode))
              .opacity(this.inputStyle.backgroundOpacity)
            }
          }
        }
        .width(this.isWide ? ((this.isNineKey && this.menuType === 3) ? 520 : 640) : this.rootWidth)
        .height((this.isKeySet || this.isEditMode) ? '100%' : this.contentHeight())
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 8, right: 8 })
      }
      .width('100%')
      .height((this.isKeySet || this.isEditMode) ? '100%' : (this.isWide ? 296 : 272))
      .alignItems(HorizontalAlign.Center)
      .backgroundColor(FcitxTheme.panelBg(this.themeMode))
      .justifyContent(FlexAlign.End)

      if (this.isMoreText) {
        CandidateCard({ inputStyle: $inputStyle })
          .width('100%')
          .height(120)
          .position({ x: 0, y: 0 })
      }
    }
    .width('100%')
    .height('100%')
    .borderRadius({ topLeft: 16, topRight: 16 })
    .clip(true)
    .onAreaChange((oldValue: Area, newValue: Area) => {
      const w = parseFloat(`${newValue.width}`)
      if (!isNaN(w)) {
        this.rootWidth = w
        this.isWide = w > 600
      }
    })
  }
}
