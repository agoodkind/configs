# OpenTofu verifies public provider packages for Terrakube's VM against these checksums.

provider "registry.opentofu.org/bpg/proxmox" {
  version     = "0.125.1"
  constraints = "0.125.1"
  hashes = [
    "h1:0PBQdQ245OYb3x1IfMOR8Q7DkFclrZimNGI3vF3bW7s=",
    "h1:5rW59L6LRGj8QrwgVIzAd1EO0HAqCY+fBLNIorqHmq4=",
    "h1:Bf30Sovnn+C3NqaLUlFoNQFi//gg9UC45d+FhyXTcTY=",
    "h1:EfVr7fzJKnqZg8Wib2mFvGaE8PTb6Y1Z5WgtK/fPrEY=",
    "h1:Qgw8u8JeqFc8CQ72devJNBTJgD1BD26mk1JR4TGMi6M=",
    "h1:SGNtEnZv+fyw3M/F7C6fm33oKtnOb9H84a+jZuxUN/8=",
    "h1:apzbIq8jG1TTcT9+MVz5p9dj0DNYmYq7CDSLSL9d0go=",
    "h1:bCJxJrkU3MEuKOdejMXDot3LfVJTl9fF6xrQAakDYQw=",
    "h1:c6NNC1bFibD8X/we2+3YrH54dWxBi6MICHg8AsnUGlE=",
    "h1:dJ21ol+Rq5WEBJsYtZeNISAmDOniqQXXDwfakZuDT3Q=",
    "h1:eK+1o+311gTPwn9VGB974ylSDkRM+oaCPR90E8IPAr4=",
    "h1:qEvb47n4Hqve7h0SureYTwHj3wokEACk85x0JanQxQA=",
    "h1:z9bMj2x729+kRZkcNXwlrd8qUE7d5wms0L8CuhWrjo0=",
    "zh:06f91bf39de068ff0b415e4cadc0ca3513ea4f0e7386717e85e26e6850a2d656",
    "zh:153e3080fb2eb275cd7fe49af4786eecf48d8b3758dfc317c3e904eb739654d4",
    "zh:172bfc3bc627dbeda6e0d41efc7ead9d653e8d80f32dccb12f791375537300be",
    "zh:29bccf97d6a38cd148826b33693279ac541261a2f9921c97c30a546cb069f145",
    "zh:2aa41b037487e924a561ec9f0a1223f207ad4cb29376d367310773abb6ea3adf",
    "zh:4a52ebfb779ec561b18589515da5a29cf266237b91481647e4daa78c3ec7af4b",
    "zh:4b36dd49b74be340d8e8523bbad021b78b859c01caa15fc4fdf6a5f508de6c40",
    "zh:54926ea5ae5cbeb66d2c5e2cc30d916984e1a0c2bfd57543b9f53fe8ddbba545",
    "zh:7b6e3914c936c72c78ba4b4b620cb955df94518a7545b5bf98f16b847f33385c",
    "zh:8234126b8e2323035b26a89968800a123da90243863898c3cf7e2539267aec19",
    "zh:ba32fd51459d685d85bc94ec96d65f907c8d449965c1e2eafaa97e68efe3a124",
    "zh:bfd7106b11044d7363fb0885f6b32cab976a622780bb8f4c4f2eb9d09d97418e",
    "zh:ca39bfd37d68ea0e1d08efd00da78a03bf42ea8d129bfb4d29db3a052f75fb36",
    "zh:f26e0763dbe6a6b2195c94b44696f2110f7f55433dc142839be16b9697fa5597",
  ]
}

provider "registry.opentofu.org/hashicorp/http" {
  version     = "3.6.3"
  constraints = ">= 3.0.0"
  hashes = [
    "h1:4Qcn3THnwpzEH7EJvhnDYw82YM/+Fs4x5rjtaOdHIGg=",
    "h1:DWXJhjYQ66frFZ2edx766sUWDPoPTsWcO8VeL1TQmj0=",
    "h1:ISETodakZAv3gUBLFHm1+JpKB0vUXzOSmJGlyTvap0A=",
    "h1:IWCGxH32+DkaMeH7xd1SCggVeuhKnKOlkKxlRfQnSlc=",
    "h1:JrmuoX6FTlDFJDqveHpyO0xCOyWd40BVTAEFGmwbsPI=",
    "h1:OqnVFnmMgeKLZ0l32P80o6DdAhd2ug0nJmEcngf6u/U=",
    "h1:Se19S4Etttxlm6u/fT0JbvqfsTJjNusWK5pe2Hb1Aso=",
    "h1:Sj+741LS543TKq6nf2MXCKzhzEygGgE8ptZKZhWh1N0=",
    "h1:T8pVs0L1oME182/NXYte0G65aOxNod8fhKd6Gi7l+04=",
    "h1:VYtHHeZQ+jzrqFppK/eAzdj3dMXn4wPYvfWn9STSaKg=",
    "h1:Xkog5MBnip5VSOe8gkMAg/s+fBSpuc2yOPtoMY78mVQ=",
    "h1:Xoun8WNhPBF/Acv6vvBJcOtPS30rWL8bDbPBXAZkWXA=",
    "h1:b8JSDcp7TH6fQYII+ZZSrMlyAyyP8oSA6FPLs+2Hm3g=",
    "h1:bK4m/bKTU8PjLG4G3wEdoRjqmFSB222h1ue0Jxdsp1U=",
    "h1:sIiP0wiUT/sXTzwxUoAcEnTgxDkWQZUspChLs/SbXI8=",
    "zh:0551a71cf3c063c8c4925fb3bc95e9145da6440887e8513040ea49ea1ecf61ed",
    "zh:19f379bb524434d05f5c917371c8d993491058cf577a6c66ebbf1b26a9924003",
    "zh:2da5794d9f33f5ba8bdc74de7422b3289f1862be7583fcd86328d28a35a533d9",
    "zh:3e3d463e11d3a0d1eb54d4a4936d5de42395271e00a0aa884b27f00ca98d246d",
    "zh:476a140b360acb9ca589b7de6a5a8a379aabab4e034fd2dbf4be033c21749907",
    "zh:47f46c2a71075a414049f9c3382dad1b6a0fa3b02a67ed8b7db1e7e24dac1960",
    "zh:5845ccfc22524f8b2b76a8b790569183e70962b05f8767738edcd4a1b86c0c23",
    "zh:80b341609f5f962f709bae424860334e69e1fe6d12b9027f9c0355a1da63eb02",
    "zh:94cd85fd04a0b36a8e622efc63e08c34a6ba135713dd9c7a60059af55aea6876",
    "zh:abee98f71480a9485f85dee138d9c120d0a0bccb77c700e03fe9585ad0538673",
    "zh:ba330dc3fd22cb646d225b0e5e1263a1aa5493c7e880f97b22788e3702a93acd",
    "zh:c3534ef0998dba2a3b79d4c993197ed86f1482dd451479ae8244d92cf7b3b3a9",
    "zh:d2a2d76caa8256430cae2238f91ca4d5cdb8aa50cccd0c057c97c229ae8508d5",
    "zh:ec3f1132210103816061bcff2043e852d9dc2add1857af4620f49059771e1646",
    "zh:f3294fc74d18ada739f968b4e0b5ec65c0acb6a821c777909c6c54e3c54cf771",
  ]
}

provider "registry.opentofu.org/cyrilgdn/postgresql" {
  version     = "1.27.0"
  constraints = "1.27.0"
  hashes = [
    "h1:5be+jcoe5sS3aD3tFn13InwkxvZ95VuOMaZJYdZXXz0=",
    "h1:6Mi1dcvlHV1gvpcaEf+QyPEXFp/LPC5/xWQBmzovv/U=",
    "h1:H5UYFJy+3iklZo00r0uTNlrT3uuVSDhUgzqxHpfghUM=",
    "h1:HoFL1TIDra7hTTv9P0fUg7JVrQbWQ0YtNKkB8JjKB9M=",
    "h1:JkgdtCLYqr4+tfdTwRc+N85iyN7ANBQYmb4hn0eWzRg=",
    "h1:OLbc15TOdKw2afn+M5H8MjQQRbYbEpiWDSj7yHg6iEw=",
    "h1:WHVLiTX0Ulbf7wyFBux/kZOspi+2Cg1yFq3fwfeqQPQ=",
    "h1:dIplgyRd4Wg77EVRbhTc4W+dnvXkCwWE41Bmj4OKqz0=",
    "h1:fR52H/U1NNzU8a8qGVvhj3vx6vDdOT24fowIwGf/lJU=",
    "h1:huK2u/JFEN/mschoq2n/MFUDRz5Ly5NsKHNGpdn85vg=",
    "h1:kWkVWth1PpQWiY3LmFRde/e2p3PIEJkCer7yJbLquNc=",
    "h1:pdlWrvkg2ficJWEU7MtiIUoNwroBDwbH5YgeFXcltCg=",
    "h1:tWad1aEohwjjr/Lx7+RDKdEHQ9XoBTntW9WUMBwYIeE=",
    "zh:0d6fa6f12393f19b95652932c1a53984096bca2dfe27ce8c50f2f7881bae1b75",
    "zh:1c962ce9e73d96b368354607fd30dc55313c39f03f7ca5f3dea64e143b4f7c06",
    "zh:289b4a93b310d698914025bd0990f5c7e1eef21ce1db171ae3bd2970e69ea302",
    "zh:36960ffa44073d0fd71ed37d0d5e65e981d9ac009e69791c874a8903f06d7cfc",
    "zh:3936aa067c45bf8c2867bd5753f918c64b4d4214d29c999422343a8848ef25df",
    "zh:69c15b2dfa6e013fd9317a6edb3e5fa85f5bd32d581174ff8c6ec9ebbb88a31e",
    "zh:74b990f51f92035a6a5cd5f1ba8a427c5781bd5d2531f5dffb704325364459a2",
    "zh:91d45dbd0593a1f53c4cf4198a999545961937893cf16e2347b4e64bccbb626a",
    "zh:a50ed48b61d1745f9c185174a56c849c88413ea1adc7409d07947853468d8663",
    "zh:bc7cbe107bfcf9b57ba3f2ef5e64b205117d09b50528834250772b8c548fdfe3",
    "zh:c91ee6aa986bb89f69737354ea422292d39fd18410da92ba951e1203fbd9c3ef",
    "zh:f8cfdb72240d759d7a20f05cd098edbdd44f3b97a6067d7ea2ce29910356d27a",
    "zh:fa08178b78d23158945483fbdadee90aab7a741089600de27ec19b457d8c6928",
  ]
}

provider "registry.opentofu.org/dfns/tunnel" {
  version     = "1.10.3"
  constraints = "1.10.3"
  hashes = [
    "h1:BZCWPvvuPuOAbmBXkWvl+VVTTyCYNa6GKor0FJLyn34=",
    "h1:HSAh310522f8DS5UaRWy0dbxBs3UMszrISbJdxL4XSk=",
    "h1:J//46d6as8gXfFR6wnYwukrtWP7/QPagV2IQuPHRhY8=",
    "h1:JseoM0Qbrz2lbdL4NboOuhQtpBENi4fMv0F5rRFbHFg=",
    "h1:TWze/QnCMDwwp8lGmnv3IOlE61s0fRWEM4cX3+Q4YqY=",
    "h1:U0FTcx+iaob1i+4ADH6UIJd1j4oNq1XO2be/RAhBA9g=",
    "h1:Y1u2jpDxclwVtN5ZIsRtQxCP812KYNztZeM9WHoU/Ls=",
    "h1:fMVg75at6w9pGpI2oO4fIpY0X+U6b/ABsiMAEmO0quk=",
    "h1:hOytebNlL3f++0wrqQRId2mQRvazls+NxUMtBU/U8NQ=",
    "h1:hzkxsrLtJux8Q9A8iZ+C03bg1bI+okaMB0EVR3kI6zk=",
    "h1:lWx/R0t4fOj+UEZZfvmlbftdbV4NJscelY6l3QHkEHc=",
    "h1:lcgIxmcHP6AJ9M0EXcfKslDAwxAtAHnKa6G9n2Aafp8=",
    "h1:wEEmHKMN0JxiCStKgfg/GCLnHnKAVfS/jDvJIg1/Xco=",
    "zh:0ae3dd21cfdfe50546a903a147c7dd1978f30b8a1143a717c9ffda77dc1eaa28",
    "zh:0cdaeddc1ad9d9c7a89bb5fa60b128e289fe58859c0366a24475af8294cdd61f",
    "zh:379eb50dd31b20f4de22720ac0cd389659a37d2f03863c35348359e1ca009d7b",
    "zh:5336a004ab5130f71eca14591905d0541a639ed4d7cd43029f84a3dbd3652583",
    "zh:64943b992af7cb37db36f3e425a37c465166a4d1a8b369a587592f065e2c1e5b",
    "zh:890df766e9b839623b1f0437355032a3c006226a6c200cd911e15ee1a9014e9f",
    "zh:a8d0b3f99d32c11cd29d52313c3662e37e55122919f7ab36a2ee4e782fc41e9e",
    "zh:aaece3ed41b7daa223479af3224992634454e14071d2a51792eb4d918f4f177c",
    "zh:ad548c9f862387dcff2e4dbc59fd8f18fe5a1db360b68273ccf573ca7619c27b",
    "zh:cb4eca32ef509e8ac2d1dcfcd9fb5786b3f2eea0922def9da2f9270e53f5f628",
    "zh:ce0fdcae259fd542867c000d0e260226545cf56f153675776149a8d1760af290",
    "zh:db98a46ab64ede456b6140a54c268ad6e458af1a29863c6b4faf1c4b2034fd30",
    "zh:e8d11ff20081d302e102cc71549940b5ba761e8fa9952da4e9b14710e3ce2fa3",
    "zh:f1f3ce599057a55e6551557bd243f4909286c85da612cec67a919bb016b992c7",
  ]
}
