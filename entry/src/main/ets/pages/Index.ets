import sendableColorSpaceManager from '@ohos.graphics.sendableColorSpaceManager';
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { _del, _select } from '../_Data/Rdb';
import { Outlay_Income } from '../_Data/Outlay_Income';

// 定义类型接口
interface DayStats {
  outlay: number;
  income: number;
}

interface GroupedDataItem {
  dateKey: string;
  items: Outlay_Income[];
}

class DayGroupSource implements IDataSource {
  private groups: GroupedDataItem[] = []
  private listeners: DataChangeListener[] = []
  private revision: number = 0

  totalCount(): number {
    return this.groups.length
  }

  getData(index: number): GroupedDataItem {
    return this.groups[index]
  }

  getKey(group: GroupedDataItem): string {
    // 删除记录后日期不变，重新加载时也要刷新当天的明细和合计
    return `${this.revision}_${group.dateKey}`
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) === -1) {
      this.listeners.push(listener)
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const index: number = this.listeners.indexOf(listener)
    if (index !== -1) {
      this.listeners.splice(index, 1)
    }
  }

  reload(groups: GroupedDataItem[]): void {
    this.groups = groups
    this.revision++
    this.listeners.forEach((listener: DataChangeListener) => listener.onDataReloaded())
  }
}

@Entry
@Component
struct Index {

  @State Outlay: number = 10 //支出
  @State Income: number = 10 //收入
  @State dataList: Outlay_Income[] = [] // 数据列表
  @State isLoading: boolean = true // 加载状态
  private groupedDataList: DayGroupSource = new DayGroupSource() // 分组后的数据

  private listscorller: Scroller = new Scroller();
  @Builder
  delButton(index: number){
    Button(){
      Text('X')
        .fontColor(Color.Red)
        .textAlign(TextAlign.Center)
    }
    .width(30).height(30)
    .fontColor(Color.Red)
    .buttonStyle(ButtonStyleMode.NORMAL)
    .onClick(() => {
      _del(this.context,index)
      this.loadData()
    })
    .margin({left: 20})

  }

  private context: common.UIAbilityContext =
    getContext(this) as common.UIAbilityContext

  aboutToAppear() {
    this.loadData()
  }

  // 加载数据方法
  async loadData() {
    try {
      this.isLoading = true
      console.log('开始加载数据...')
      this.dataList = await _select(this.context)
      console.log('数据加载完成，条数:', this.dataList.length)

      // 计算总支出和总收入
      this.calculateTotals()
      // 分组数据
      this.groupData()
    } catch (error) {
      console.error('加载数据失败:', error)
      this.dataList = []
      this.groupedDataList.reload([])
    } finally {
      this.isLoading = false
    }
  }

  // 计算总支出和总收入
  calculateTotals() {
    let totalOutlay = 0
    let totalIncome = 0

    this.dataList.forEach(item => {
      const amount = parseFloat(item.pfunds as string)
      if (item.pout_in === '支出') {
        totalOutlay += amount
      } else if (item.pout_in === '收入') {
        totalIncome += amount
      }
    })

    this.Outlay = totalOutlay
    this.Income = totalIncome
  }

  // 按日期分组数据
  private groupData() {
    let groupedMap: Map<string, Outlay_Income[]> = new Map()

    this.dataList.forEach(item => {
      // 将时间戳转换为日期（去掉时分秒）
      let date = new Date(item.pdate as number)
      let dateKey = new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime().toString()

      if (!groupedMap.has(dateKey)) {
        groupedMap.set(dateKey, [])
      }
      let currentItems = groupedMap.get(dateKey)
      if (currentItems) {
        currentItems.push(item)
      }
    })

    // 转换为数组并排序
    let tempList: GroupedDataItem[] = []
    groupedMap.forEach((items, dateKey) => {
      tempList.push({ dateKey: dateKey, items: items })
    })

    // 排序
    tempList.sort((a, b) => parseInt(b.dateKey) - parseInt(a.dateKey))
    this.groupedDataList.reload(tempList)
  }

  // 计算单日支出收入统计
  private calculateDayStats(dayData: Outlay_Income[]): DayStats {
    let outlay = 0
    let income = 0

    dayData.forEach(item => {
      const amount = parseFloat(item.pfunds as string)
      if (item.pout_in === '支出') {
        outlay += amount
      } else if (item.pout_in === '收入') {
        income += amount
      }
    })

    return { outlay, income }
  }

  // 格式化日期（显示月/日）
  private formatDate(timestamp: number): string {
    const date = new Date(timestamp)
    return `${date.getMonth() + 1}月${date.getDate()}日`
  }

  // 格式化金额
  formatAmount(amount: string): string {
    return `¥${parseFloat(amount).toFixed(2)}`
  }

  build() {
    RelativeContainer() {
      Column(){
        Text('本月支出')
          .fontColor(Color.White)
          .fontSize(18)
        Text('¥ '+ this.Outlay.toFixed(2))
          .fontColor(Color.White)
          .fontSize(28)
        Text('本月收入:(元):¥ '+ this.Income.toFixed(2))
          .fontColor(Color.White)
          .fontSize(18)
      }
      .id('title')
      .width('90%')
      .height('15%')
      .margin(20)
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.SpaceBetween)

      Column(){
        // 数据显示区域
        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(50)
              .height(50)
            Text('加载中...')
              .fontSize(16)
              .fontColor('#666666')
              .margin({ top: 10 })
          }
          .width('100%')
          .height(200)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else if (this.dataList.length === 0) {
          // 无数据状态
          Column() {
            Text('暂无数据')
              .fontSize(16)
              .fontColor('#999999')
              .margin({ top: 10 })
          }
          .width('100%')
          .height(200)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          // 有数据时的列表
          List({ space: 10 }) {
            LazyForEach(this.groupedDataList, (groupItem: GroupedDataItem) => {
              ListItem() {
                Column() {
                  // 日期和支出收入统计
                  Row() {
                    Text(this.formatDate(parseInt(groupItem.dateKey)))
                      .fontSize(18)
                      .fontColor('#333333')
                      .fontWeight(FontWeight.Medium)

                    Blank()

                    Text(`支出:¥${this.calculateDayStats(groupItem.items).outlay.toFixed(2)} 收入:¥${this.calculateDayStats(groupItem.items).income.toFixed(2)}`)
                      .fontSize(14)
                      .fontColor('#666666')
                  }
                  .width('100%')
                  .padding({ left: 15, right: 15, top: 10, bottom: 5 })

                  Divider()
                    .strokeWidth(1)
                    .color('#F0F0F0')
                    .width('95%')

                  // 该日期的所有记录
                  List({scroller: this.listscorller}) {
                    ForEach(groupItem.items, (item: Outlay_Income, index: number) => {
                      ListItem() {
                        // 信息区域
                        Column({ space: 4 }) {
                          Row() {
                            Text(item.ptype as string)
                              .fontSize(16)
                              .fontColor('#333333')
                              .fontWeight(FontWeight.Medium)

                            Blank()

                            Text(`¥${parseFloat(item.pfunds as string).toFixed(2)}`)
                              .fontSize(16)
                              .fontColor(item.pout_in === '收入' ? '#4CAF50' : '#FF6B6B')
                              .fontWeight(FontWeight.Medium)
                          }
                          .width('100%')

                          Row() {
                            Text(item.pout_in as string)
                              .fontSize(12)
                              .fontColor('#666666')

                            Blank()

                            Text(this.formatDate(item.pdate as number))
                              .fontSize(12)
                              .fontColor('#999999')
                          }
                          .width('100%')
                        }
                        .layoutWeight(1)
                        .margin({ left: 10 })
                      }
                      .width('100%')
                      .padding(12)
                      .backgroundColor(Color.White)
                      .borderRadius(8)
                      .margin({ bottom: 8 })
                      .swipeAction({
                        end: this.delButton(item.pid)
                      })
                    })
                  }
                  .width('100%')
                  .padding({ left: 10, right: 10, bottom: 10 })
                }
                .width('100%')
                .backgroundColor('#F8F9FA')
                .borderRadius(12)
                .margin({ bottom: 10 })
              }
            }, (groupItem: GroupedDataItem): string => this.groupedDataList.getKey(groupItem))
          }
          .width('100%')
          .height('100%')
          .padding(10)
        }
      }
      .id('center')
      .width('90%')
      .height('70%')
      .margin(10)
      .borderRadius(20)
      .border({radius:20, color: Color.Transparent})
      .alignRules({
        top: {anchor: 'title', align: VerticalAlign.Bottom},
        middle: {anchor: '__container__', align: HorizontalAlign.Center}
      })
      .backgroundColor(Color.White)

      Row(){
        Column({space: 5}){
          Image($rawfile('首页_selected.png'))
            .width('28')
          Text('首页')
            .fontSize(16)
            .fontColor('#ff128ff5')
        }
        .backgroundColor(Color.Transparent)

        Button({type: ButtonType.Circle}){
          Column({space: 10}){
            Image($rawfile('加.png'))
              .width('58')
          }
        }
        .onClick(()=> {
          router.pushUrl({
            url: 'pages/AddItem'
          })
        })
        .backgroundColor(Color.White)

        Button(){
          Column({space: 5}){
            Image($rawfile('统计.png'))
              .width('28')
            Text('统计')
              .fontSize(16)
              .fontColor(Color.White)
          }
          .backgroundColor(Color.Transparent)
        }
        .onClick(()=> {
          router.pushUrl({
            url: 'pages/Statistics'
          })
        })
        .buttonStyle(ButtonStyleMode.NORMAL)
      }
      .width('90%')
      .height('10%')
      .margin({top: -10, left: 10, right: 10})
      .justifyContent(FlexAlign.SpaceEvenly)
      .alignItems(VerticalAlign.Bottom)
      .alignRules({
        bottom: {anchor: '__container__', align: VerticalAlign.Bottom},
        middle: {anchor: '__container__', align: HorizontalAlign.Center}
      })
      .margin(10)
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#ff1e3246')
  }
}