import { router } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { _select } from '../_Data/Rdb'
import { Outlay_Income } from '../_Data/Outlay_Income'

// 定义类型接口
interface DayStats {
  outlay: number;
  income: number;
  netAmount: number; // 净收入（收入-支出）
}

interface GroupedDataItem {
  dateKey: string;
  items: Outlay_Income[];
  stats: DayStats;
}

@Entry
@Component
struct Statistics {

  private Month = [
    "1月", "2月", "3月", "4月", "5月", "6月",
    "7月", "8月", "9月", "10月", "11月", "12月"
  ]
  @State selectedIndex: number = new Date().getMonth() // 默认选中当前月
  @State Outlay: number = 0 //支出
  @State Income: number = 0 //收入
  @State dataList: Outlay_Income[] = [] // 所有数据
  @State filteredDataList: Outlay_Income[] = [] // 按月份筛选后的数据
  @State groupedDataList: GroupedDataItem[] = [] // 分组后的数据
  @State isLoading: boolean = true // 加载状态

  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext

  aboutToAppear() {
    this.loadData()
  }

  // 加载数据方法
  async loadData() {
    try {
      this.isLoading = true
      this.dataList = await _select(this.context)

      // 根据当前选中的月份筛选数据
      this.filterDataByMonth()
    } catch (error) {
      console.error('加载数据失败:', error)
      this.dataList = []
      this.filteredDataList = []
      this.groupedDataList = []
    } finally {
      this.isLoading = false
    }
  }

  // 根据选中的月份筛选数据
  private filterDataByMonth() {
    if (this.dataList.length === 0) {
      this.filteredDataList = []
      this.groupedDataList = []
      this.Outlay = 0
      this.Income = 0
      return
    }

    // 获取选中年份（当前年）
    const currentYear = new Date().getFullYear()
    // 选中的月份（0-11）
    const selectedMonth = this.selectedIndex

    // 筛选该月份的数据
    this.filteredDataList = this.dataList.filter(item => {
      const itemDate = new Date(item.pdate as number)
      return itemDate.getFullYear() === currentYear &&
        itemDate.getMonth() === selectedMonth
    })

    console.log(`筛选 ${selectedMonth + 1}月数据，共 ${this.filteredDataList.length} 条`)

    // 计算总支出和总收入
    this.calculateTotals()
    // 分组数据
    this.groupData()
  }

  // 计算总支出和总收入
  calculateTotals() {
    let totalOutlay = 0
    let totalIncome = 0

    this.filteredDataList.forEach(item => {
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

    this.filteredDataList.forEach(item => {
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

    // 转换为数组并计算统计信息
    let tempList: GroupedDataItem[] = []
    groupedMap.forEach((items, dateKey) => {
      let stats = this.calculateDayStats(items)
      tempList.push({
        dateKey: dateKey,
        items: items,
        stats: stats
      })
    })

    // 按日期倒序排序
    tempList.sort((a, b) => parseInt(b.dateKey) - parseInt(a.dateKey))
    this.groupedDataList = tempList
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

    return {
      outlay: outlay,
      income: income,
      netAmount: income - outlay
    }
  }

  // 格式化日期（显示月/日）
  private formatDate(timestamp: number): string {
    const date = new Date(timestamp)
    return `${date.getMonth() + 1}月${date.getDate()}日`
  }

  // 获取当前年份和月份显示
  private getCurrentMonthYear(): string {
    const currentYear = new Date().getFullYear()
    return `${currentYear}年${this.Month[this.selectedIndex]}`
  }

  build() {
    RelativeContainer() {

      // 第一行
      Row({space: 2}){
        Text('月账单')
          .fontSize(24)
          .fontColor(Color.White)
          .margin(6)
        Divider()
          .vertical(true)
          .strokeWidth(2)
          .margin(6)
          .height(20)
          .color(Color.Gray)
        Scroll(){
          Row({space: 30}){
            ForEach(this.Month, (item: string, index: number)=>{
              Button({type: ButtonType.Normal}){
                Text(item)
                  .fontSize(24)
                  .fontColor(this.selectedIndex === index ? Color.White: Color.Gray)
              }
              .height('100%')
              .buttonStyle(ButtonStyleMode.NORMAL)
              .backgroundColor(Color.Transparent)
              .onClick(()=> {
                this.selectedIndex = index
                // 切换月份时重新筛选数据
                this.filterDataByMonth()
              })
            })
          }
          .margin({top: -5})
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('60%')
        .height('100%')
        .margin(5)
      }
      .id('title')
      .width('100%')
      .height('5%')
      .margin(10)

      // 显示当前选中的年月
      Row() {
        Text(this.getCurrentMonthYear())
          .fontSize(16)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
      }
      .id('monthYear')
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .alignRules({
        top: {anchor: 'title', align: VerticalAlign.Bottom}
      })
      .margin({top: 5})

      //第二行 收入,支出
      Row(){
        Column({space: 10}){
          Text('本月支出(元)')
            .fontSize(14)
            .fontColor(Color.White)
          Text('¥ ' + this.Outlay.toFixed(2))
            .fontSize(28)
            .fontColor(Color.White)
        }
        Column({space: 10}){
          Text('本月收入(元)')
            .fontSize(14)
            .fontColor(Color.White)
          Text('¥ ' + this.Income.toFixed(2))
            .fontSize(28)
            .fontColor(Color.White)
        }
      }
      .id('Statistics_bar')
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
      .alignRules({
        top: {anchor: 'monthYear', align: VerticalAlign.Bottom}
      })
      .margin({top: 20})

      // 第三行 统计明细
      Column(){
        Text('统计明细')
          .fontSize(24)
          .margin(10)
        Divider()
          .strokeWidth(2)

        Column(){
          if (this.isLoading) {
            // 加载中状态
            Column() {
              LoadingProgress()
                .width(40)
                .height(40)
              Text('加载中...')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ top: 8 })
            }
            .width('100%')
            .height(120)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          } else if (this.groupedDataList.length === 0) {
            // 无数据状态
            Column() {
              Text('本月暂无数据')
                .fontSize(16)
                .fontColor('#999999')
            }
            .width('100%')
            .height(120)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          } else {
            // 有数据时的列表
            List({ space: 8 }) {
              ForEach(this.groupedDataList, (groupItem: GroupedDataItem) => {
                ListItem() {
                  Row() {
                    // 左侧：日期
                    Column() {
                      Text(this.formatDate(parseInt(groupItem.dateKey)))
                        .fontSize(16)
                        .fontColor('#333333')
                        .fontWeight(FontWeight.Medium)
                    }
                    .width('25%')
                    .justifyContent(FlexAlign.Center)
                    .alignItems(HorizontalAlign.Center)

                    // 右侧：金额和收支情况（分两行）
                    Column({ space: 4 }) {
                      // 第一行：金额（正负显示）
                      Row() {
                        Text(groupItem.stats.netAmount >= 0 ? '+' : '')
                          .fontSize(18)
                          .fontColor(groupItem.stats.netAmount >= 0 ? '#4CAF50' : '#FF6B6B')
                        Text(`¥${Math.abs(groupItem.stats.netAmount).toFixed(2)}`)
                          .fontSize(18)
                          .fontColor(groupItem.stats.netAmount >= 0 ? '#4CAF50' : '#FF6B6B')
                          .fontWeight(FontWeight.Medium)
                      }
                      .width('100%')
                      .justifyContent(FlexAlign.Start)
                      // 第二行：整天的收支情况
                      Row() {
                        Text(`支出:¥${groupItem.stats.outlay.toFixed(2)}`)
                          .fontSize(12)
                          .fontColor('#FF6B6B')
                        Divider()
                          .vertical(true)
                          .height(10)
                          .strokeWidth(1)
                          .color('#CCCCCC')
                          .margin({left: 10,right: 10})

                        Text(`收入:¥${groupItem.stats.income.toFixed(2)}`)
                          .fontSize(12)
                          .fontColor('#4CAF50')
                      }
                      .width('100%')
                      .justifyContent(FlexAlign.Start)
                    }
                    .width('75%')
                    .padding({ left: 10 })
                  }
                  .width('100%')
                  .height(70)
                  .padding(10)
                  .backgroundColor(Color.White)
                  .borderRadius(10)
                  .shadow({ radius: 2, color: '#1A000000', offsetX: 0, offsetY: 1 })
                }
              })
            }
            .width('100%')
            .height('100%')
            .padding(10)
          }
        }
        .width('100%')
        .layoutWeight(1)
      }
      .id('Statistics_Panel')
      .width('90%')
      .height('65%')
      .backgroundColor(Color.White)
      .borderRadius(20)
      .border({radius:20, color: Color.Transparent})
      .alignRules({
        top: {anchor: 'Statistics_bar', align: VerticalAlign.Bottom},
        middle: {anchor: '__container__', align: HorizontalAlign.Center}
      })
      .margin({top: 30})

      // 底部导航栏
      Row(){
        Button(){
          Column({space: 5}){
            Image($rawfile('首页.png'))
              .width('28')
            Text('首页')
              .fontSize(16)
              .fontColor(Color.White)
          }
          .backgroundColor(Color.Transparent)
        }
        .onClick(()=> {
          router.pushUrl({
            url: 'pages/Index'
          })
        })
        .buttonStyle(ButtonStyleMode.NORMAL)

        Button({type: ButtonType.Circle}){
          Column({space: 10}){
            Image($rawfile('加.png'))
              .width('58')
          }
        }
        .backgroundColor(Color.White)
        .onClick(()=> {
          router.pushUrl({
            url: 'pages/AddItem'
          })
        })

        Column({space: 5}){
          Image($rawfile('统计_selected.png'))
            .width('28')
          Text('统计')
            .fontSize(16)
            .fontColor('#ff128ff5')
        }
        .backgroundColor(Color.Transparent)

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