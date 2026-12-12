# k-codec-bencode

K0269 · 字典序编码 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.bittorrent.org/beps/bep_0003.html 解析字典、列表、字节串和不限位数的整数字面量。按原始字节严格递增检查键，拒绝重复、负零与非最短长度写法。返回值及载荷范围和父索引，深度最多 128。根限字典，不解释上层元数据。

## 使用与验证

在消费项目运行 `k add kense-labs/k-codec-bencode` 和 `k lock`，然后在源码中使用 `import codec_bencode;`。

[实现](codec_bencode.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

六种有序二进制键两两组合、三档深度与终止符开关，核对排序错误偏移、父级和输出边界。另测 bencodepy 0.9.5 固定向量、所有截断、空记录、非规范整数、长度溢出、未知字段及追加重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
