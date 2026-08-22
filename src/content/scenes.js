export const scenes = {
  qiongsang_chongmang_intro: {
    id: "qiongsang_chongmang_intro",
    location: "穷桑",
    speaker: "重芒",
    line: "大祭快开始了。",
    actions: [
      {
        id: "acknowledge_ritual",
        label: "我知道了",
        response: "重芒点了点头，目光仍望向祭场。"
      },
      {
        id: "ask_preparation",
        label: "要准备什么？",
        response: "重芒说，还差几样祭材，需要尽快确认。"
      },
      {
        id: "ask_east_sea",
        label: "东海最近发生什么了吗？",
        condition: "knows_chongmang_dies_in_east_sea",
        response: "重芒微微一怔：你为何忽然问起东海？"
      }
    ]
  }
};
