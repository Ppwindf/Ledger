export class name_icon{
  pid?: number
  pname?: string
  picon?: Resource;

  constructor( id: number, name: string, icon:Resource ) {
    this.pid = id
    this.pname = name
    this.picon = icon
  }

}