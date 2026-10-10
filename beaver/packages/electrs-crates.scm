;;; Pinned inputs from Blockstream electrs dd09701 Cargo.lock.
;;; Regenerate with guix import crate --lockfile=Cargo.lock electrs, then
;;; retain the unbundling snippets below.  Git inputs are single-crate sources.
(define-module (beaver packages electrs-crates)
  #:use-module (guix build-system cargo)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:export (lookup-cargo-inputs
            rust-secp256k1-sys-0.4.2
            rust-secp256k1-sys-0.10.1
            rust-tikv-jemalloc-sys-0.6.1+5.3.0-1-ge13ca993e8ccb9ba9847cc330696e02839f328f7))

(define rust-addr2line-0.25.1
  (crate-source "addr2line" "0.25.1"
                "0jwb96gv17vdr29hbzi0ha5q6jkpgjyn7rjlg5nis65k41rk0p8v"))

(define rust-adler2-2.0.1
  (crate-source "adler2" "2.0.1"
                "1ymy18s9hs7ya1pjc9864l30wk8p2qfqdi7mhhcc5nfakxbij09j"))

(define rust-aho-corasick-1.1.4
  (crate-source "aho-corasick" "1.1.4"
                "00a32wb2h07im3skkikc495jvncf62jl6s96vwc7bhi70h9imlyx"))

(define rust-alloca-0.4.0
  (crate-source "alloca" "0.4.0"
                "1x6p4387rz6j7h342kp3b7bgvqzyl9mibf959pkfk9xflrgd19z5"))

(define rust-android-system-properties-0.1.5
  (crate-source "android_system_properties" "0.1.5"
                "04b3wrz12837j7mdczqd95b732gw5q7q66cv4yn4646lvccp57l1"))

(define rust-anes-0.1.6
  (crate-source "anes" "0.1.6"
                "16bj1ww1xkwzbckk32j2pnbn5vk6wgsl3q4p3j9551xbcarwnijb"))

(define rust-ansi-term-0.12.1
  (crate-source "ansi_term" "0.12.1"
                "1ljmkbilxgmhavxvxqa7qvm6f3fjggi7q2l3a72q9x0cxjvrnanm"))

(define rust-anstyle-1.0.13
  (crate-source "anstyle" "1.0.13"
                "0y2ynjqajpny6q0amvfzzgw0gfw3l47z85km4gvx87vg02lcr4ji"))

(define rust-anyhow-1.0.102
  (crate-source "anyhow" "1.0.102"
                "0b447dra1v12z474c6z4jmicdmc5yxz5bakympdnij44ckw2s83z"))

(define rust-arraydeque-0.5.1
  (crate-source "arraydeque" "0.5.1"
                "0dn2xdfg3rkiqsh8a6achnmvf5nf11xk33xgjzpksliab4yjx43x"))

(define rust-arrayref-0.3.9
  (crate-source "arrayref" "0.3.9"
                "1jzyp0nvp10dmahaq9a2rnxqdd5wxgbvp8xaibps3zai8c9fi8kn"))

(define rust-arrayvec-0.7.6
  (crate-source "arrayvec" "0.7.6"
                "0l1fz4ccgv6pm609rif37sl5nv5k6lbzi7kkppgzqzh1vwix20kw"))

(define rust-ascii-1.1.0
  (crate-source "ascii" "1.1.0"
                "05nyyp39x4wzc1959kv7ckwqpkdzjd9dw4slzyjh73qbhjcfqayr"))

(define rust-async-trait-0.1.89
  (crate-source "async-trait" "0.1.89"
                "1fsxxmz3rzx1prn1h3rs7kyjhkap60i7xvi0ldapkvbb14nssdch"))

(define rust-atomic-waker-1.1.2
  (crate-source "atomic-waker" "1.1.2"
                "1h5av1lw56m0jf0fd3bchxq8a30xv0b4wv8s4zkp4s0i7mfvs18m"))

(define rust-atty-0.2.14
  (crate-source "atty" "0.2.14"
                "1s7yslcs6a28c5vz7jwj63lkfgyx8mx99fdirlhi9lbhhzhrpcyr"))

(define rust-autocfg-1.5.0
  (crate-source "autocfg" "1.5.0"
                "1s77f98id9l4af4alklmzq46f21c980v13z2r1pcxx6bqgw0d1n0"))

(define rust-axum-0.6.20
  (crate-source "axum" "0.6.20"
                "1gynqkg3dcy1zd7il69h8a3zax86v6qq5zpawqyn87mr6979x0iv"))

(define rust-axum-core-0.3.4
  (crate-source "axum-core" "0.3.4"
                "0b1d9nkqb8znaba4qqzxzc968qwj4ybn4vgpyz9lz4a7l9vsb7vm"))

(define rust-backtrace-0.3.76
  (crate-source "backtrace" "0.3.76"
                "1mibx75x4jf6wz7qjifynld3hpw3vq6sy3d3c9y5s88sg59ihlxv"))

(define rust-base-x-0.2.11
  (crate-source "base-x" "0.2.11"
                "0w02sdqvg7zwm91agb2phikw4ri8jmncw32paxsv8ra1jv8ckfsc"))

(define rust-base58ck-0.1.0
  (crate-source "base58ck" "0.1.0"
                "0pv0k3d1q3lnqisqrb3padx0cmh2rrr4ag4iq62s8bisb946d39c"))

(define rust-base64-0.10.1
  (crate-source "base64" "0.10.1"
                "13k6bvd3n6dm7jqn9x918w65dd9xhx454bqphbnv0bkd6n9dj98b"))

(define rust-base64-0.13.1
  (crate-source "base64" "0.13.1"
                "1s494mqmzjb766fy1kqlccgfg2sdcjb6hzbvzqv2jw65fdi5h6wy"))

(define rust-base64-0.21.7
  (crate-source "base64" "0.21.7"
                "0rw52yvsk75kar9wgqfwgb414kvil1gn7mqkrhn9zf1537mpsacx"))

(define rust-base64-0.22.1
  (crate-source "base64" "0.22.1"
                "1imqzgh7bxcikp5vx3shqvw9j09g9ly0xr0jma0q66i52r7jbcvj"))

(define rust-base64-compat-1.0.0
  (crate-source "base64-compat" "1.0.0"
                "1mw89d9wnisgwgxzmfjsz58611zign8jdp9hjbj4367q8qklv3as"))

(define rust-bech32-0.8.1
  (crate-source "bech32" "0.8.1"
                "12xzbgh12v3wnv5gc4rnr6vyylyghc9xhxzp9b3ib7v3znxz17yg"))

(define rust-bech32-0.11.1
  (crate-source "bech32" "0.11.1"
                "0zwfapdphq2fnd1f75hs6zfya75sgwzdwlbdih5b3ivz6xl74qrj"))

(define rust-bincode-1.3.3
  (crate-source "bincode" "1.3.3"
                "1bfw3mnwzx5g1465kiqllp5n4r10qrqy88kdlp3jfwnq2ya5xx5i"))

(define rust-bindgen-0.72.1
  (crate-source "bindgen" "0.72.1"
                "15bq73y3wd3x3vxh3z3g72hy08zs8rxg1f0i1xsrrd6g16spcdwr"))

(define rust-bitcoin-0.27.1
  (crate-source "bitcoin" "0.27.1"
                "0kgyhcm2k40gw56av1ycnwzgsf6yfk8d6b9imqamqb34v5mdyhcs"))

(define rust-bitcoin-0.32.8
  (crate-source "bitcoin" "0.32.8"
                "0rhg1kmqb17ci4b2wxxnfsgl0zd69ys4lx5gk3z50zs0q2gryj8y"))

(define rust-bitcoin-internals-0.3.0
  (crate-source "bitcoin-internals" "0.3.0"
                "1lmyljcxy1466ljq2ksj97igprcry2hjkigzzrn6xc07m8abxg9h"))

(define rust-bitcoin-io-0.1.4
  (crate-source "bitcoin-io" "0.1.4"
                "0lyra579fvdnadz3csxr4jb0zbqvrks6pz0c98i9ah2vxsh3kvid"))

(define rust-bitcoin-private-0.1.0
  (crate-source "bitcoin-private" "0.1.0"
                "0mvskwi8hndf1p4d875qli4sfzmbhw1ms5jyqa7g750n05vh2abk"))

(define rust-bitcoin-test-data-0.2.0
  (crate-source "bitcoin-test-data" "0.2.0"
                "0d1zc08fxl79adginhkysg54nlddfybw9adzw5nbrqywz5a8c60c"))

(define rust-bitcoin-units-0.1.2
  (crate-source "bitcoin-units" "0.1.2"
                "1qk303kiz3qyyn4dc4bff5wr2q7j0g1k0gbyyc3nv1r5mayci1aj"))

(define rust-bitcoin-hashes-0.10.0
  (crate-source "bitcoin_hashes" "0.10.0"
                "1c25nzrd2kn5znhjgxb9n48hc7swapiln8dqqndq368x38gcjv00"))

(define rust-bitcoin-hashes-0.12.0
  (crate-source "bitcoin_hashes" "0.12.0"
                "009515xwsczs6qh6qwlmkziff758nggk4nb44c5v5m0kic8ncw2x"))

(define rust-bitcoin-hashes-0.14.1
  (crate-source "bitcoin_hashes" "0.14.1"
                "12swfhl07crwybpys0i3xsws29hyd2d1m4rffw0zjba81jw89v16"))

(define rust-bitcoincore-rpc-0.19.0
  (crate-source "bitcoincore-rpc" "0.19.0"
                "1vl09sfqrni4blwpkff6in0k56plqqk63hxv9gxsy8fk1yp27pdf"))

(define rust-bitcoincore-rpc-json-0.19.0
  (crate-source "bitcoincore-rpc-json" "0.19.0"
                "06p7y0cps9b3k5rvgiixk5acjld6j9akxxqfx048bfgsqn1rb46q"))

(define rust-bitcoind-0.36.1
  (crate-source "bitcoind" "0.36.1"
                "0999kjkcyp47ww2k42asv7zvkzljwyaivhj9rhlbwbclgh5n5rkw"))

(define rust-bitflags-1.3.2
  (crate-source "bitflags" "1.3.2"
                "12ki6w8gn1ldq7yz9y680llwk5gmrhrzszaa17g1sbrw2r2qvwxy"))

(define rust-bitflags-2.11.0
  (crate-source "bitflags" "2.11.0"
                "1bwjibwry5nfwsfm9kjg2dqx5n5nja9xymwbfl6svnn8jsz6ff44"))

(define rust-bumpalo-3.20.2
  (crate-source "bumpalo" "3.20.2"
                "1jrgxlff76k9glam0akhwpil2fr1w32gbjdf5hpipc7ld2c7h82x"))

(define rust-byteorder-1.5.0
  (crate-source "byteorder" "1.5.0"
                "0jzncxyf404mwqdbspihyzpkndfgda450l0893pz5xj685cg5l0z"))

(define rust-bytes-1.11.1
  (crate-source "bytes" "1.11.1"
                "0czwlhbq8z29wq0ia87yass2mzy1y0jcasjb8ghriiybnwrqfx0y"))

(define rust-bzip2-0.4.4
  (crate-source "bzip2" "0.4.4"
                "1y27wgqkx3k2jmh4k26vra2kqjq1qc1asww8hac3cv1zxyk1dcdx"))

(define rust-bzip2-sys-0.1.13+1.0.8
  (crate-source "bzip2-sys" "0.1.13+1.0.8"
                "056c39pgjh4272bdslv445f5ry64xvb0f7nph3z7860ln8rzynr2"))

(define rust-cast-0.3.0
  (crate-source "cast" "0.3.0"
                "1dbyngbyz2qkk0jn2sxil8vrz3rnpcj142y184p9l4nbl9radcip"))

(define rust-cc-1.2.56
  (crate-source "cc" "1.2.56"
                "1chvh9g2izhqad7vzy4cc7xpdljdvqpsr6x6hv1hmyqv3mlkbgxf"))

(define rust-cexpr-0.6.0
  (crate-source "cexpr" "0.6.0"
                "0rl77bwhs5p979ih4r0202cn5jrfsrbgrksp40lkfz5vk1x3ib3g"))

(define rust-cfg-expr-0.15.8
  (crate-source "cfg-expr" "0.15.8"
                "00lgf717pmf5qd2qsxxzs815v6baqg38d6m5i6wlh235p14asryh"))

(define rust-cfg-if-1.0.4
  (crate-source "cfg-if" "1.0.4"
                "008q28ajc546z5p2hcwdnckmg0hia7rnx52fni04bwqkzyrghc4k"))

(define rust-chrono-0.4.44
  (crate-source "chrono" "0.4.44"
                "1c64mk9a235271j5g3v4zrzqqmd43vp9vki7vqfllpqf5rd0fwy6"))

(define rust-chunked-transfer-1.5.0
  (crate-source "chunked_transfer" "1.5.0"
                "00a9h3csr1xwkqrzpz5kag4h92zdkrnxq4ppxidrhrx29syf6kbf"))

(define rust-ciborium-0.2.2
  (crate-source "ciborium" "0.2.2"
                "03hgfw4674im1pdqblcp77m7rc8x2v828si5570ga5q9dzyrzrj2"))

(define rust-ciborium-io-0.2.2
  (crate-source "ciborium-io" "0.2.2"
                "0my7s5g24hvp1rs1zd1cxapz94inrvqpdf1rslrvxj8618gfmbq5"))

(define rust-ciborium-ll-0.2.2
  (crate-source "ciborium-ll" "0.2.2"
                "1n8g4j5rwkfs3rzfi6g1p7ngmz6m5yxsksryzf5k72ll7mjknrjp"))

(define rust-clang-sys-1.8.1
  (crate-source "clang-sys" "1.8.1"
                "1x1r9yqss76z8xwpdanw313ss6fniwc1r7dzb5ycjn0ph53kj0hb"))

(define rust-clap-2.34.0
  (crate-source "clap" "2.34.0"
                "071q5d8jfwbazi6zhik9xwpacx5i6kb2vkzy060vhf0c3120aqd0"))

(define rust-clap-4.5.60
  (crate-source "clap" "4.5.60"
                "02h3nzznssjgp815nnbzk0r62y2iw03kdli75c233kirld6z75r7"))

(define rust-clap-builder-4.5.60
  (crate-source "clap_builder" "4.5.60"
                "0xk8mdizvmmn6w5ij5cwhy5pbgyac4w9pfvl6nqmjl7a5hql38i4"))

(define rust-clap-lex-1.0.0
  (crate-source "clap_lex" "1.0.0"
                "0c8888qi1l9sayqlv666h8s0yxn2qc6jr88v1zagk43mpjjjx0is"))

(define rust-const-fn-0.4.11
  (crate-source "const_fn" "0.4.11"
                "0vivr7wh8554synaamzwaiypgqd9mlx110cnc1irbl02mjjjr2ig"))

(define rust-cookie-0.14.4
  (crate-source "cookie" "0.14.4"
                "0ldryjb41r8n0ar2pya0bajlxr8s4j59fjkmyi5ppg1932rdg983"))

(define rust-cookie-0.18.1
  (crate-source "cookie" "0.18.1"
                "0iy749flficrlvgr3hjmf3igr738lk81n5akzf4ym4cs6cxg7pjd"))

(define rust-cookie-store-0.12.0
  (crate-source "cookie_store" "0.12.0"
                "1lqhmdwgnyvi1mjmw4rbgd02fwav4aabpg4vcld23d8c9g5dy61q"))

(define rust-cookie-store-0.22.1
  (crate-source "cookie_store" "0.22.1"
                "01jjqwlg3v76b627ar6mm8bgshjv51kag16swg5cc3k1rw1w3chm"))

(define rust-core-foundation-0.9.4
  (crate-source "core-foundation" "0.9.4"
                "13zvbbj07yk3b61b8fhwfzhy35535a583irf23vlcg59j7h9bqci"))

(define rust-core-foundation-sys-0.8.7
  (crate-source "core-foundation-sys" "0.8.7"
                "12w8j73lazxmr1z0h98hf3z623kl8ms7g07jch7n4p8f9nwlhdkp"))

(define rust-corepc-client-0.10.0
  (crate-source "corepc-client" "0.10.0"
                "1wqmyjy2dnznjqdka7c6wl6xvjv6h8nmwyw9lmkd28wv46wvhmbp"))

(define rust-corepc-node-0.10.1
  (crate-source "corepc-node" "0.10.1"
                "1h3xc7kd6bzq3pr5fqc11gkf1mnd5xdiq0xk7ci2x0f35q3930vn"))

(define rust-corepc-types-0.10.1
  (crate-source "corepc-types" "0.10.1"
                "1dnbv5nbra8y8f085ccldpvphw1h0rgk851bz616zdi30a5vfbf2"))

(define rust-crc32fast-1.5.0
  (crate-source "crc32fast" "1.5.0"
                "04d51liy8rbssra92p0qnwjw8i9rm9c4m3bwy19wjamz1k4w30cl"))

(define rust-criterion-0.8.2
  (crate-source "criterion" "0.8.2"
                "1wwq9pfildrkqgb5pq3mwmv297kvvsizkx7m6sjzk4i4mar4c04m"))

(define rust-criterion-plot-0.8.2
  (crate-source "criterion-plot" "0.8.2"
                "1si9mrnzgs0123mr6d5pmhxq29rxph2q6pbvwjal6mav9wphmn6q"))

(define rust-crossbeam-0.8.4
  (crate-source "crossbeam" "0.8.4"
                "1a5c7yacnk723x0hfycdbl91ks2nxhwbwy46b8y5vyy0gxzcsdqi"))

(define rust-crossbeam-channel-0.5.15
  (crate-source "crossbeam-channel" "0.5.15"
                "1cicd9ins0fkpfgvz9vhz3m9rpkh6n8d3437c3wnfsdkd3wgif42"))

(define rust-crossbeam-deque-0.8.6
  (crate-source "crossbeam-deque" "0.8.6"
                "0l9f1saqp1gn5qy0rxvkmz4m6n7fc0b3dbm6q1r5pmgpnyvi3lcx"))

(define rust-crossbeam-epoch-0.9.18
  (crate-source "crossbeam-epoch" "0.9.18"
                "03j2np8llwf376m3fxqx859mgp9f83hj1w34153c7a9c7i5ar0jv"))

(define rust-crossbeam-queue-0.3.12
  (crate-source "crossbeam-queue" "0.3.12"
                "059igaxckccj6ndmg45d5yf7cm4ps46c18m21afq3pwiiz1bnn0g"))

(define rust-crossbeam-utils-0.8.21
  (crate-source "crossbeam-utils" "0.8.21"
                "0a3aa2bmc8q35fb67432w16wvi54sfmb69rk9h5bhd18vw0c99fh"))

(define rust-crunchy-0.2.4
  (crate-source "crunchy" "0.2.4"
                "1mbp5navim2qr3x48lyvadqblcxc1dm0lqr0swrkkwy2qblvw3s6"))

(define rust-deranged-0.5.8
  (crate-source "deranged" "0.5.8"
                "0711df3w16vx80k55ivkwzwswziinj4dz05xci3rvmn15g615n3w"))

(define rust-dircpy-0.3.19
  (crate-source "dircpy" "0.3.19"
                "070k84wvc4d364rglwvhjk7psj938nmxh98rs58rspvza6q231d8"))

(define rust-dirs-6.0.0
  (crate-source "dirs" "6.0.0"
                "0knfikii29761g22pwfrb8d0nqpbgw77sni9h2224haisyaams63"))

(define rust-dirs-sys-0.5.0
  (crate-source "dirs-sys" "0.5.0"
                "1aqzpgq6ampza6v012gm2dppx9k35cdycbj54808ksbys9k366p0"))

(define rust-discard-1.0.4
  (crate-source "discard" "1.0.4"
                "1h67ni5bxvg95s91wgicily4ix7lcw7cq0a5gy9njrybaibhyb91"))

(define rust-displaydoc-0.2.5
  (crate-source "displaydoc" "0.2.5"
                "1q0alair462j21iiqwrr21iabkfnb13d6x5w95lkdg21q2xrqdlp"))

(define rust-document-features-0.2.12
  (crate-source "document-features" "0.2.12"
                "0qcgpialq3zgvjmsvar9n6v10rfbv6mk6ajl46dd4pj5hn3aif6l"))

(define rust-either-1.15.0
  (crate-source "either" "1.15.0"
                "069p1fknsmzn9llaizh77kip0pqmcwpdsykv2x30xpjyija5gis8"))

(define rust-electrum-client-0.8.0.d379235
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/Blockstream/rust-electrum-client")
          (commit "d3792352992a539afffbe11501d1aff9fd5b919d")))
    (file-name (git-file-name "rust-electrum-client" "0.8.0.d379235"))
    (sha256 (base32 "17cdmg5x7qpiy8r41is4b3i6xdf2mgdisda0bq7nphf25qcmsd0w"))))

(define rust-electrumd-0.1.0.9897271
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/shesek/electrumd")
          (commit "9897271b3538ef1e20166ec870746af8167a8d4b")))
    (file-name (git-file-name "rust-electrumd" "0.1.0.9897271"))
    (sha256 (base32 "0ryg6p76793h9wnclhfdl2vq2kbakiskw1k47jllb8pgymrj1ki6"))))

(define rust-elements-0.26.1
  (crate-source "elements" "0.26.1"
                "1qrkhz6r9yjg7mcmffc1ws3ifcb8r4zzgcq11gacwajx9hv2nmlx"))

(define rust-elementsd-0.11.0
  (crate-source "elementsd" "0.11.0"
                "1npg0p14zwgri6whdmy2jf11qwm882k9p0vj3gk9rb8sb6gzfszl"))

(define rust-encoding-rs-0.8.35
  (crate-source "encoding_rs" "0.8.35"
                "1wv64xdrr9v37rqqdjsyb8l8wzlcbab80ryxhrszvnj59wy0y0vm"))

(define rust-equivalent-1.0.2
  (crate-source "equivalent" "1.0.2"
                "03swzqznragy8n0x31lqc78g2af054jwivp7lkrbrc0khz74lyl7"))

(define rust-errno-0.2.8
  (crate-source "errno" "0.2.8"
                "18cnqgk8r6lq1n5cfy3bryiyz9zkqr10dxj49sa3fkzfamih8fgn"))

(define rust-errno-0.3.14
  (crate-source "errno" "0.3.14"
                "1szgccmh8vgryqyadg8xd58mnwwicf39zmin3bsn63df2wbbgjir"))

(define rust-errno-dragonfly-0.1.2
  (crate-source "errno-dragonfly" "0.1.2"
                "1grrmcm6q8512hkq5yzch3yv8wafflc2apbmsaabiyk44yqz2s5a"))

(define rust-error-chain-0.12.4
  (crate-source "error-chain" "0.12.4"
                "1z6y5isg0il93jp287sv7pn10i4wrkik2cpyk376wl61rawhcbrd"))

(define rust-fastrand-2.3.0
  (crate-source "fastrand" "2.3.0"
                "1ghiahsw1jd68df895cy5h3gzwk30hndidn3b682zmshpgmrx41p"))

(define rust-filetime-0.2.27
  (crate-source "filetime" "0.2.27"
                "1nspbkm1d1km7xfljcbl565swqxrihqyin8bqppig2gf3qal927r"))

(define rust-find-msvc-tools-0.1.9
  (crate-source "find-msvc-tools" "0.1.9"
                "10nmi0qdskq6l7zwxw5g56xny7hb624iki1c39d907qmfh3vrbjv"))

(define rust-flate2-1.1.9
  (crate-source "flate2" "1.1.9"
                "0g2pb7cxnzcbzrj8bw4v6gpqqp21aycmf6d84rzb6j748qkvlgw4"))

(define rust-fnv-1.0.7
  (crate-source "fnv" "1.0.7"
                "1hc2mcqha06aibcaza94vbi81j6pr9a1bbxrxjfhc91zin8yr7iz"))

(define rust-foldhash-0.1.5
  (crate-source "foldhash" "0.1.5"
                "1wisr1xlc2bj7hk4rgkcjkz3j2x4dhd1h9lwk7mj8p71qpdgbi6r"))

(define rust-form-urlencoded-1.2.2
  (crate-source "form_urlencoded" "1.2.2"
                "1kqzb2qn608rxl3dws04zahcklpplkd5r1vpabwga5l50d2v4k6b"))

(define rust-futures-channel-0.3.32
  (crate-source "futures-channel" "0.3.32"
                "07fcyzrmbmh7fh4ainilf1s7gnwvnk07phdq77jkb9fpa2ffifq7"))

(define rust-futures-core-0.3.32
  (crate-source "futures-core" "0.3.32"
                "07bbvwjbm5g2i330nyr1kcvjapkmdqzl4r6mqv75ivvjaa0m0d3y"))

(define rust-futures-executor-0.3.32
  (crate-source "futures-executor" "0.3.32"
                "17aplz3ns74qn7a04qg7qlgsdx5iwwwkd4jvdfra6hl3h4w9rwms"))

(define rust-futures-io-0.3.32
  (crate-source "futures-io" "0.3.32"
                "063pf5m6vfmyxj74447x8kx9q8zj6m9daamj4hvf49yrg9fs7jyf"))

(define rust-futures-macro-0.3.32
  (crate-source "futures-macro" "0.3.32"
                "0ys4b1lk7s0bsj29pv42bxsaavalch35rprp64s964p40c1bfdg8"))

(define rust-futures-sink-0.3.32
  (crate-source "futures-sink" "0.3.32"
                "14q8ml7hn5a6gyy9ri236j28kh0svqmrk4gcg0wh26rkazhm95y3"))

(define rust-futures-task-0.3.32
  (crate-source "futures-task" "0.3.32"
                "14s3vqf8llz3kjza33vn4ixg6kwxp61xrysn716h0cwwsnri2xq3"))

(define rust-futures-util-0.3.32
  (crate-source "futures-util" "0.3.32"
                "1mn60lw5kh32hz9isinjlpw34zx708fk5q1x0m40n6g6jq9a971q"))

(define rust-getrandom-0.2.17
  (crate-source "getrandom" "0.2.17"
                "1l2ac6jfj9xhpjjgmcx6s1x89bbnw9x6j9258yy6xjkzpq0bqapz"))

(define rust-getrandom-0.3.4
  (crate-source "getrandom" "0.3.4"
                "1zbpvpicry9lrbjmkd4msgj3ihff1q92i334chk7pzf46xffz7c9"))

(define rust-getrandom-0.4.1
  (crate-source "getrandom" "0.4.1"
                "1v7fm84f2jh6x7w3bd2ncl3sw29wnb0rhg7xya1pd30i02cg77hk"))

(define rust-gimli-0.32.3
  (crate-source "gimli" "0.32.3"
                "1iqk5xznimn5bfa8jy4h7pa1dv3c624hzgd2dkz8mpgkiswvjag6"))

(define rust-glob-0.3.3
  (crate-source "glob" "0.3.3"
                "106jpd3syfzjfj2k70mwm0v436qbx96wig98m4q8x071yrq35hhc"))

(define rust-h2-0.3.27
  (crate-source "h2" "0.3.27"
                "0b92141hilij015av6i5ziw9xfx4py3lbjy17yc35z5ih01sbv0b"))

(define rust-half-2.7.1
  (crate-source "half" "2.7.1"
                "0jyq42xfa6sghc397mx84av7fayd4xfxr4jahsqv90lmjr5xi8kf"))

(define rust-hashbrown-0.12.3
  (crate-source "hashbrown" "0.12.3"
                "1268ka4750pyg2pbgsr43f0289l5zah4arir2k4igx5a8c6fg7la"))

(define rust-hashbrown-0.15.5
  (crate-source "hashbrown" "0.15.5"
                "189qaczmjxnikm9db748xyhiw04kpmhm9xj9k9hg0sgx7pjwyacj"))

(define rust-hashbrown-0.16.1
  (crate-source "hashbrown" "0.16.1"
                "004i3njw38ji3bzdp9z178ba9x3k0c1pgy8x69pj7yfppv4iq7c4"))

(define rust-heck-0.5.0
  (crate-source "heck" "0.5.0"
                "1sjmpsdl8czyh9ywl3qcsfsq9a307dg4ni2vnlwgnzzqhc4y0113"))

(define rust-hermit-abi-0.1.19
  (crate-source "hermit-abi" "0.1.19"
                "0cxcm8093nf5fyn114w8vxbrbcyvv91d4015rdnlgfll7cs6gd32"))

(define rust-hermit-abi-0.5.2
  (crate-source "hermit-abi" "0.5.2"
                "1744vaqkczpwncfy960j2hxrbjl1q01csm84jpd9dajbdr2yy3zw"))

(define rust-hex-conservative-0.2.2
  (crate-source "hex-conservative" "0.2.2"
                "17qba5mg59b15gld8jz7xywzi6vj8ycipr041k26fqk0mhc6v87x"))

(define rust-hex-lit-0.1.1
  (crate-source "hex_lit" "0.1.1"
                "1g8bln2js2c49ray6fy6c9bk9wfm5hnwjspx7jqng60m7whx249h"))

(define rust-home-0.5.12
  (crate-source "home" "0.5.12"
                "13bjyzgx6q9srnfvl43dvmhn93qc8mh5w7cylk2g13sj3i3pyqnc"))

(define rust-http-0.2.12
  (crate-source "http" "0.2.12"
                "1w81s4bcbmcj9bjp7mllm8jlz6b31wzvirz8bgpzbqkpwmbvn730"))

(define rust-http-1.4.0
  (crate-source "http" "1.4.0"
                "06iind4cwsj1d6q8c2xgq8i2wka4ps74kmws24gsi1bzdlw2mfp3"))

(define rust-http-body-0.4.6
  (crate-source "http-body" "0.4.6"
                "1lmyjfk6bqk6k9gkn1dxq770sb78pqbqshga241hr5p995bb5skw"))

(define rust-http-body-1.0.1
  (crate-source "http-body" "1.0.1"
                "111ir5k2b9ihz5nr9cz7cwm7fnydca7dx4hc7vr16scfzghxrzhy"))

(define rust-http-body-util-0.1.3
  (crate-source "http-body-util" "0.1.3"
                "0jm6jv4gxsnlsi1kzdyffjrj8cfr3zninnxpw73mvkxy4qzdj8dh"))

(define rust-httparse-1.10.1
  (crate-source "httparse" "1.10.1"
                "11ycd554bw2dkgw0q61xsa7a4jn1wb1xbfacmf3dbwsikvkkvgvd"))

(define rust-httpdate-1.0.3
  (crate-source "httpdate" "1.0.3"
                "1aa9rd2sac0zhjqh24c9xvir96g188zldkx0hr6dnnlx5904cfyz"))

(define rust-hyper-0.14.32
  (crate-source "hyper" "0.14.32"
                "1rvcb0smz8q1i0y6p7rwxr02x5sclfg2hhxf3g0774zczn0cgps1"))

(define rust-hyper-1.8.1
  (crate-source "hyper" "1.8.1"
                "04cxr8j5y86bhxxlyqb8xkxjskpajk7cxwfzzk4v3my3a3rd9cia"))

(define rust-hyper-timeout-0.4.1
  (crate-source "hyper-timeout" "0.4.1"
                "1c8k3g8k2yh1gxvsx9p7amkimgxhl9kafwpj7jyf8ywc5r45ifdv"))

(define rust-hyper-util-0.1.20
  (crate-source "hyper-util" "0.1.20"
                "186zdc58hmm663csmjvrzgkr6jdh93sfmi3q2pxi57gcaqjpqm4n"))

(define rust-iana-time-zone-0.1.65
  (crate-source "iana-time-zone" "0.1.65"
                "0w64khw5p8s4nzwcf36bwnsmqzf61vpwk9ca1920x82bk6nwj6z3"))

(define rust-iana-time-zone-haiku-0.1.2
  (crate-source "iana-time-zone-haiku" "0.1.2"
                "17r6jmj31chn7xs9698r122mapq85mfnv98bb4pg6spm0si2f67k"))

(define rust-icu-collections-2.1.1
  (crate-source "icu_collections" "2.1.1"
                "0hsblchsdl64q21qwrs4hvc2672jrf466zivbj1bwyv606bn8ssc"))

(define rust-icu-locale-core-2.1.1
  (crate-source "icu_locale_core" "2.1.1"
                "1djvdc2f5ylmp1ymzv4gcnmq1s4hqfim9nxlcm173lsd01hpifpd"))

(define rust-icu-normalizer-2.1.1
  (crate-source "icu_normalizer" "2.1.1"
                "16dmn5596la2qm0r3vih0bzjfi0vx9a20yqjha6r1y3vnql8hv2z"))

(define rust-icu-normalizer-data-2.1.1
  (crate-source "icu_normalizer_data" "2.1.1"
                "02jnzizg6q75m41l6c13xc7nkc5q8yr1b728dcgfhpzw076wrvbs"))

(define rust-icu-properties-2.1.2
  (crate-source "icu_properties" "2.1.2"
                "1v3lbmhhi7i6jgw51ikjb1p50qh5rb67grlkdnkc63l7zq1gq2q2"))

(define rust-icu-properties-data-2.1.2
  (crate-source "icu_properties_data" "2.1.2"
                "1bvpkh939rgzrjfdb7hz47v4wijngk0snmcgrnpwc9fpz162jv31"))

(define rust-icu-provider-2.1.1
  (crate-source "icu_provider" "2.1.1"
                "0576b7dizgyhpfa74kacv86y4g1p7v5ffd6c56kf1q82rvq2r5l5"))

(define rust-id-arena-2.3.0
  (crate-source "id-arena" "2.3.0"
                "0m6rs0jcaj4mg33gkv98d71w3hridghp5c4yr928hplpkgbnfc1x"))

(define rust-idna-0.2.3
  (crate-source "idna" "0.2.3"
                "1y7ca2w5qp9msgl57n03zqp78gq1bk2crqzg6kv7a542mdphm2j1"))

(define rust-idna-1.1.0
  (crate-source "idna" "1.1.0"
                "1pp4n7hppm480zcx411dsv9wfibai00wbpgnjj4qj0xa7kr7a21v"))

(define rust-idna-adapter-1.2.1
  (crate-source "idna_adapter" "1.2.1"
                "0i0339pxig6mv786nkqcxnwqa87v4m94b2653f6k3aj0jmhfkjis"))

(define rust-indexmap-1.9.3
  (crate-source "indexmap" "1.9.3"
                "16dxmy7yvk51wvnih3a3im6fp5lmx0wx76i03n06wyak6cwhw1xx"))

(define rust-indexmap-2.13.0
  (crate-source "indexmap" "2.13.0"
                "05qh5c4h2hrnyypphxpwflk45syqbzvqsvvyxg43mp576w2ff53p"))

(define rust-ipnet-2.11.0
  (crate-source "ipnet" "2.11.0"
                "0c5i9sfi2asai28m8xp48k5gvwkqrg5ffpi767py6mzsrswv17s6"))

(define rust-is-terminal-0.4.17
  (crate-source "is-terminal" "0.4.17"
                "0ilfr9n31m0k6fsm3gvfrqaa62kbzkjqpwcd9mc46klfig1w2h1n"))

(define rust-itertools-0.10.5
  (crate-source "itertools" "0.10.5"
                "0ww45h7nxx5kj6z2y6chlskxd1igvs4j507anr6dzg99x1h25zdh"))

(define rust-itertools-0.13.0
  (crate-source "itertools" "0.13.0"
                "11hiy3qzl643zcigknclh446qb9zlg4dpdzfkjaa9q9fqpgyfgj1"))

(define rust-itertools-0.14.0
  (crate-source "itertools" "0.14.0"
                "118j6l1vs2mx65dqhwyssbrxpawa90886m3mzafdvyip41w2q69b"))

(define rust-itoa-1.0.17
  (crate-source "itoa" "1.0.17"
                "1lh93xydrdn1g9x547bd05g0d3hra7pd1k4jfd2z1pl1h5hwdv4j"))

(define rust-jobserver-0.1.34
  (crate-source "jobserver" "0.1.34"
                "0cwx0fllqzdycqn4d6nb277qx5qwnmjdxdl0lxkkwssx77j3vyws"))

(define rust-js-sys-0.3.91
  (crate-source "js-sys" "0.3.91"
                "171rzgq33wc1nxkgnvhlqqwwnrifs13mg3jjpjj5nf1z0yvib5xl"))

(define rust-jsonrpc-0.12.0.aaa0af3
  (origin
    (method git-fetch)
    (uri (git-reference
          (url "https://github.com/shesek/rust-jsonrpc")
          (commit "aaa0af349bd4885a59f6f6ba1753e78279014f98")))
    (file-name (git-file-name "rust-jsonrpc" "0.12.0.aaa0af3"))
    (sha256 (base32 "0n9vgpcv52wqqcx909xfycsf5f1jpgvmby784pkw4vvd1f8n88wm"))))

(define rust-jsonrpc-0.18.0
  (crate-source "jsonrpc" "0.18.0"
                "1gz12rk9zvw9ab07pzak08yacnps1i103brwnznfyxqx6j6s6qin"))

(define rust-jwalk-0.8.1
  (crate-source "jwalk" "0.8.1"
                "0miw0074ch6p89dbvrlnz9wp13rh7542cf1ak8bx4v1mcrsq8d97"))

(define rust-kernel32-sys-0.2.2
  (crate-source "kernel32-sys" "0.2.2"
                "1389av0601a9yz8dvx5zha9vmkd6ik7ax0idpb032d28555n41vm"))

(define rust-lazy-static-1.5.0
  (crate-source "lazy_static" "1.5.0"
                "1zk6dqqni0193xg6iijh7i3i44sryglwgvx20spdvwk3r6sbrlmv"))

(define rust-leb128fmt-0.1.0
  (crate-source "leb128fmt" "0.1.0"
                "1chxm1484a0bly6anh6bd7a99sn355ymlagnwj3yajafnpldkv89"))

(define rust-libc-0.2.185
  (crate-source "libc" "0.2.185"
                "13rbdaa59l3w92q7kfcxx8zbikm99zzw54h59aqvcv5wx47jrzsj"))

(define rust-libloading-0.8.9
  (crate-source "libloading" "0.8.9"
                "0mfwxwjwi2cf0plxcd685yxzavlslz7xirss3b9cbrzyk4hv1i6p"))

(define rust-libredox-0.1.14
  (crate-source "libredox" "0.1.14"
                "02p3pxlqf54znf1jhiyyjs0i4caf8ckrd5l8ygs4i6ba3nfy6i0p"))

(define rust-librocksdb-sys-0.17.3+10.4.2
  (crate-source "librocksdb-sys" "0.17.3+10.4.2"
                "1saxhd31fz405axllvxbw8fawgwl4fmys8whghajdr8gwq7a1wnf"))

(define rust-libz-sys-1.1.24
  (crate-source "libz-sys" "1.1.24"
                "0f8879301wxgljw8snkcix90p6qbm4inp3sqrsjq9b2svv5yjda7"))

(define rust-linux-raw-sys-0.4.15
  (crate-source "linux-raw-sys" "0.4.15"
                "1aq7r2g7786hyxhv40spzf2nhag5xbw2axxc1k8z5k1dsgdm4v6j"))

(define rust-linux-raw-sys-0.12.1
  (crate-source "linux-raw-sys" "0.12.1"
                "0lwasljrqxjjfk9l2j8lyib1babh2qjlnhylqzl01nihw14nk9ij"))

(define rust-litemap-0.8.1
  (crate-source "litemap" "0.8.1"
                "0xsy8pfp9s802rsj1bq2ys2kbk1g36w5dr3gkfip7gphb5x60wv3"))

(define rust-litrs-1.0.0
  (crate-source "litrs" "1.0.0"
                "14p0kzzkavnngvybl88nvfwv031cc2qx4vaxpfwsiifm8grdglqi"))

(define rust-lock-api-0.4.14
  (crate-source "lock_api" "0.4.14"
                "0rg9mhx7vdpajfxvdjmgmlyrn20ligzqvn8ifmaz7dc79gkrjhr2"))

(define rust-log-0.4.29
  (crate-source "log" "0.4.29"
                "15q8j9c8g5zpkcw0hnd6cf2z7fxqnvsjh3rw5mv5q10r83i34l2y"))

(define rust-lz4-sys-1.11.1+lz4-1.10.0
  (crate-source "lz4-sys" "1.11.1+lz4-1.10.0"
                "1rhqnhwq05fmlc2q39ipsq0vpi0xf6w6p22j6q5x637dqvbc1n3b"))

(define rust-matchers-0.2.0
  (crate-source "matchers" "0.2.0"
                "1sasssspdj2vwcwmbq3ra18d3qniapkimfcbr47zmx6750m5llni"))

(define rust-matches-0.1.10
  (crate-source "matches" "0.1.10"
                "1994402fq4viys7pjhzisj4wcw894l53g798kkm2y74laxk0jci5"))

(define rust-matchit-0.7.3
  (crate-source "matchit" "0.7.3"
                "156bgdmmlv4crib31qhgg49nsjk88dxkdqp80ha2pk2rk6n6ax0f"))

(define rust-memchr-2.8.0
  (crate-source "memchr" "2.8.0"
                "0y9zzxcqxvdqg6wyag7vc3h0blhdn7hkq164bxyx2vph8zs5ijpq"))

(define rust-mime-0.3.17
  (crate-source "mime" "0.3.17"
                "16hkibgvb9klh0w0jk5crr5xv90l3wlf77ggymzjmvl1818vnxv8"))

(define rust-minimal-lexical-0.2.1
  (crate-source "minimal-lexical" "0.2.1"
                "16ppc5g84aijpri4jzv14rvcnslvlpphbszc7zzp6vfkddf4qdb8"))

(define rust-miniz-oxide-0.8.9
  (crate-source "miniz_oxide" "0.8.9"
                "05k3pdg8bjjzayq3rf0qhpirq9k37pxnasfn4arbs17phqn6m9qz"))

(define rust-minreq-2.14.1
  (crate-source "minreq" "2.14.1"
                "0g8mw9fncqngxrwkvyxfcid6h1lhknfpwd6aj4bddxyhv8152085"))

(define rust-mio-1.2.0
  (crate-source "mio" "1.2.0"
                "1hanrh4fwsfkdqdaqfidz48zz1wdix23zwn3r2x78am0garfbdsh"))

(define rust-nom-7.1.3
  (crate-source "nom" "7.1.3"
                "0jha9901wxam390jcf5pfa0qqfrgh8li787jx2ip0yk5b8y9hwyj"))

(define rust-num-conv-0.2.0
  (crate-source "num-conv" "0.2.0"
                "0l4hj7lp8zbb9am4j3p7vlcv47y9bbazinvnxx9zjhiwkibyr5yg"))

(define rust-num-traits-0.2.19
  (crate-source "num-traits" "0.2.19"
                "0h984rhdkkqd4ny9cif7y2azl3xdfb7768hb9irhpsch4q3gq787"))

(define rust-num-cpus-1.17.0
  (crate-source "num_cpus" "1.17.0"
                "0fxjazlng4z8cgbmsvbzv411wrg7x3hyxdq8nxixgzjswyylppwi"))

(define rust-object-0.37.3
  (crate-source "object" "0.37.3"
                "1zikiy9xhk6lfx1dn2gn2pxbnfpmlkn0byd7ib1n720x0cgj0xpz"))

(define rust-once-cell-1.21.3
  (crate-source "once_cell" "1.21.3"
                "0b9x77lb9f1j6nqgf5aka4s2qj0nly176bpbrv6f9iakk5ff3xa2"))

(define rust-oorandom-11.1.5
  (crate-source "oorandom" "11.1.5"
                "07mlf13z453fq01qff38big1lh83j8l6aaglf63ksqzzqxc0yyfn"))

(define rust-opentelemetry-0.20.0
  (crate-source "opentelemetry" "0.20.0"
                "0m2cg0kqv8hplm3w6aajjm4yl05k19a5k9bidzmjyv8fphvxk4cm"))

(define rust-opentelemetry-http-0.9.0
  (crate-source "opentelemetry-http" "0.9.0"
                "12shasrr0zg63gh8050wm2xlw1ppkb2a8c1my3x373hxw704wnf7"))

(define rust-opentelemetry-otlp-0.13.0
  (crate-source "opentelemetry-otlp" "0.13.0"
                "0x8jghmb6qd9im2ahs5z1swgkmxlks9vxbzsyfcl11im85f5lpky"))

(define rust-opentelemetry-proto-0.3.0
  (crate-source "opentelemetry-proto" "0.3.0"
                "1sybqkq48gifj6cic3n1jxx5gcnkmwkf1gg41rfr134zm8agiqxi"))

(define rust-opentelemetry-semantic-conventions-0.12.0
  (crate-source "opentelemetry-semantic-conventions" "0.12.0"
                "0scjg1lyrlykvqc8bgzm8dqrxv89kr7b5wg70240cdfi18sgkjbk"))

(define rust-opentelemetry-api-0.20.0
  (crate-source "opentelemetry_api" "0.20.0"
                "16sv4rdm417v3d3mkk9vgksx7fvlk2qqpnm3dhhb3c9x68jzg0ca"))

(define rust-opentelemetry-sdk-0.20.0
  (crate-source "opentelemetry_sdk" "0.20.0"
                "09l0vl76yv61pp93vr2kf4khc3x9sjhapjwzg4wq3m0j0rd713ps"))

(define rust-option-ext-0.2.0
  (crate-source "option-ext" "0.2.0"
                "0zbf7cx8ib99frnlanpyikm1bx8qn8x602sw1n7bg6p9x94lyx04"))

(define rust-ordered-float-3.9.2
  (crate-source "ordered-float" "3.9.2"
                "1p3jkxlz89ndm4lmwr2n5kdnckhm5pcmqqkihkag259dff8c7qgi"))

(define rust-page-size-0.6.0
  (crate-source "page_size" "0.6.0"
                "1nj0rrwpvagagssljbm29ww1iyrrg15p1q4sk70r2cfi9qcv5m9h"))

(define rust-parking-lot-0.12.5
  (crate-source "parking_lot" "0.12.5"
                "06jsqh9aqmc94j2rlm8gpccilqm6bskbd67zf6ypfc0f4m9p91ck"))

(define rust-parking-lot-core-0.9.12
  (crate-source "parking_lot_core" "0.9.12"
                "1hb4rggy70fwa1w9nb0svbyflzdc69h047482v2z3sx2hmcnh896"))

(define rust-percent-encoding-2.3.2
  (crate-source "percent-encoding" "2.3.2"
                "083jv1ai930azvawz2khv7w73xh8mnylk7i578cifndjn5y64kwv"))

(define rust-pin-project-1.1.11
  (crate-source "pin-project" "1.1.11"
                "05zm3y3bl83ypsr6favxvny2kys4i19jiz1y18ylrbxwsiz9qx7i"))

(define rust-pin-project-internal-1.1.11
  (crate-source "pin-project-internal" "1.1.11"
                "1ik4mpb92da75inmjvxf2qm61vrnwml3x24wddvrjlqh1z9hxcnr"))

(define rust-pin-project-lite-0.2.17
  (crate-source "pin-project-lite" "0.2.17"
                "1kfmwvs271si96zay4mm8887v5khw0c27jc9srw1a75ykvgj54x8"))

(define rust-pin-utils-0.1.0
  (crate-source "pin-utils" "0.1.0"
                "117ir7vslsl2z1a7qzhws4pd01cg2d3338c47swjyvqv2n60v1wb"))

(define rust-pkg-config-0.3.32
  (crate-source "pkg-config" "0.3.32"
                "0k4h3gnzs94sjb2ix6jyksacs52cf1fanpwsmlhjnwrdnp8dppby"))

(define rust-plain-0.2.3
  (crate-source "plain" "0.2.3"
                "19n1xbxb4wa7w891268bzf6cbwq4qvdb86bik1z129qb0xnnnndl"))

(define rust-plotters-0.3.7
  (crate-source "plotters" "0.3.7"
                "0ixpy9svpmr2rkzkxvvdpysjjky4gw104d73n7pi2jbs7m06zsss"))

(define rust-plotters-backend-0.3.7
  (crate-source "plotters-backend" "0.3.7"
                "0ahpliim4hrrf7d4ispc2hwr7rzkn6d6nf7lyyrid2lm28yf2hnz"))

(define rust-plotters-svg-0.3.7
  (crate-source "plotters-svg" "0.3.7"
                "0w56sxaa2crpasa1zj0bhxzihlapqfkncggavyngg0w86anf5fji"))

(define rust-potential-utf-0.1.4
  (crate-source "potential_utf" "0.1.4"
                "0xxg0pkfpq299wvwln409z4fk80rbv55phh3f1jhjajy5x1ljfdp"))

(define rust-powerfmt-0.2.0
  (crate-source "powerfmt" "0.2.0"
                "14ckj2xdpkhv3h6l5sdmb9f1d57z8hbfpdldjc2vl5givq2y77j3"))

(define rust-ppv-lite86-0.2.21
  (crate-source "ppv-lite86" "0.2.21"
                "1abxx6qz5qnd43br1dd9b2savpihzjza8gb4fbzdql1gxp2f7sl5"))

(define rust-prettyplease-0.2.37
  (crate-source "prettyplease" "0.2.37"
                "0azn11i1kh0byabhsgab6kqs74zyrg69xkirzgqyhz6xmjnsi727"))

(define rust-proc-macro-hack-0.5.20+deprecated
  (crate-source "proc-macro-hack" "0.5.20+deprecated"
                "0s402hmcs3k9nd6rlp07zkr1lz7yimkmcwcbgnly2zr44wamwdyw"))

(define rust-proc-macro2-1.0.106
  (crate-source "proc-macro2" "1.0.106"
                "0d09nczyaj67x4ihqr5p7gxbkz38gxhk4asc0k8q23g9n85hzl4g"))

(define rust-prometheus-0.14.0
  (crate-source "prometheus" "0.14.0"
                "0fpl98whrg5j4bpb3qfswii4yfa58zws7rl7rnd0m58bimnk599w"))

(define rust-prost-0.11.9
  (crate-source "prost" "0.11.9"
                "1kc1hva2h894hc0zf6r4r8fsxfpazf7xn5rj3jya9sbrsyhym0hb"))

(define rust-prost-derive-0.11.9
  (crate-source "prost-derive" "0.11.9"
                "1d3mw2s2jba1f7wcjmjd6ha2a255p2rmynxhm1nysv9w1z8xilp5"))

(define rust-protobuf-3.7.2
  (crate-source "protobuf" "3.7.2"
                "1x4riz4znnjsqpdxnhxj0aq8rfivmbv4hfqmd3gbbn77v96isnnn"))

(define rust-protobuf-support-3.7.2
  (crate-source "protobuf-support" "3.7.2"
                "1mnpn2q96bxm2vidh86m5p2x5z0z8rgfyixk1wlgjiqa3vrw4diy"))

(define rust-publicsuffix-1.5.6
  (crate-source "publicsuffix" "1.5.6"
                "0gr1k9ngl18iix80vab5y193fa32h7srr171ilydj9qazwqwxd4m"))

(define rust-qstring-0.7.2
  (crate-source "qstring" "0.7.2"
                "0khhcpwifis87r5chr4jiv3w1bkswcf226c0yjx809pzbzkglr6l"))

(define rust-quote-1.0.44
  (crate-source "quote" "1.0.44"
                "1r7c7hxl66vz3q9qizgjhy77pdrrypqgk4ghc7260xvvfb7ypci1"))

(define rust-r-efi-5.3.0
  (crate-source "r-efi" "5.3.0"
                "03sbfm3g7myvzyylff6qaxk4z6fy76yv860yy66jiswc2m6b7kb9"))

(define rust-rand-0.8.5
  (crate-source "rand" "0.8.5"
                "013l6931nn7gkc23jz5mm3qdhf93jjf0fg64nz2lp4i51qd8vbrl"))

(define rust-rand-0.9.2
  (crate-source "rand" "0.9.2"
                "1lah73ainvrgl7brcxx0pwhpnqa3sm3qaj672034jz8i0q7pgckd"))

(define rust-rand-chacha-0.3.1
  (crate-source "rand_chacha" "0.3.1"
                "123x2adin558xbhvqb8w4f6syjsdkmqff8cxwhmjacpsl1ihmhg6"))

(define rust-rand-chacha-0.9.0
  (crate-source "rand_chacha" "0.9.0"
                "1jr5ygix7r60pz0s1cv3ms1f6pd1i9pcdmnxzzhjc3zn3mgjn0nk"))

(define rust-rand-core-0.6.4
  (crate-source "rand_core" "0.6.4"
                "0b4j2v4cb5krak1pv6kakv4sz6xcwbrmy2zckc32hsigbrwy82zc"))

(define rust-rand-core-0.9.5
  (crate-source "rand_core" "0.9.5"
                "0g6qc5r3f0hdmz9b11nripyp9qqrzb0xqk9piip8w8qlvqkcibvn"))

(define rust-rayon-1.11.0
  (crate-source "rayon" "1.11.0"
                "13x5fxb7rn4j2yw0cr26n7782jkc7rjzmdkg42qxk3xz0p8033rn"))

(define rust-rayon-core-1.13.0
  (crate-source "rayon-core" "1.13.0"
                "14dbr0sq83a6lf1rfjq5xdpk5r6zgzvmzs5j6110vlv2007qpq92"))

(define rust-redox-syscall-0.5.18
  (crate-source "redox_syscall" "0.5.18"
                "0b9n38zsxylql36vybw18if68yc9jczxmbyzdwyhb9sifmag4azd"))

(define rust-redox-syscall-0.7.3
  (crate-source "redox_syscall" "0.7.3"
                "05mys0g4faa5l7dqvl4y8395b42yshs2qlvysdvijlwhx1s0mrvc"))

(define rust-redox-users-0.5.2
  (crate-source "redox_users" "0.5.2"
                "1b17q7gf7w8b1vvl53bxna24xl983yn7bd00gfbii74bcg30irm4"))

(define rust-regex-1.12.3
  (crate-source "regex" "1.12.3"
                "0xp2q0x7ybmpa5zlgaz00p8zswcirj9h8nry3rxxsdwi9fhm81z1"))

(define rust-regex-automata-0.4.14
  (crate-source "regex-automata" "0.4.14"
                "13xf7hhn4qmgfh784llcp2kzrvljd13lb2b1ca0mwnf15w9d87bf"))

(define rust-regex-syntax-0.8.10
  (crate-source "regex-syntax" "0.8.10"
                "02jx311ka0daxxc7v45ikzhcl3iydjbbb0mdrpc1xgg8v7c7v2fw"))

(define rust-reqwest-0.11.27
  (crate-source "reqwest" "0.11.27"
                "0qjary4hpplpgdi62d2m0xvbn6lnzckwffm0rgkm2x51023m6ryx"))

(define rust-ring-0.16.20
  (crate-source "ring" "0.16.20"
                "1z682xp7v38ayq9g9nkbhhfpj6ygralmlx7wdmsfv8rnw99cylrh"))

(define rust-ring-0.17.14
  (crate-source "ring" "0.17.14"
                "1dw32gv19ccq4hsx3ribhpdzri1vnrlcfqb2vj41xn4l49n9ws54"))

(define rust-rocksdb-0.24.0
  (crate-source "rocksdb" "0.24.0"
                "0kz3zi0zzhilc7wx9s03zx49g58iaki6601cv03vszdis80azdyx"))

(define rust-rustc-demangle-0.1.27
  (crate-source "rustc-demangle" "0.1.27"
                "17f0jl6lgsy8kwxdzxp3s2wmipvlpna03kkc4vkqr1gwv5lqh2xm"))

(define rust-rustc-hash-2.1.1
  (crate-source "rustc-hash" "2.1.1"
                "03gz5lvd9ghcwsal022cgkq67dmimcgdjghfb5yb5d352ga06xrm"))

(define rust-rustc-version-0.2.3
  (crate-source "rustc_version" "0.2.3"
                "02h3x57lcr8l2pm0a645s9whdh33pn5cnrwvn5cb57vcrc53x3hk"))

(define rust-rustix-0.38.44
  (crate-source "rustix" "0.38.44"
                "0m61v0h15lf5rrnbjhcb9306bgqrhskrqv7i1n0939dsw8dbrdgx"))

(define rust-rustix-1.1.4
  (crate-source "rustix" "1.1.4"
                "14511f9yjqh0ix07xjrjpllah3325774gfwi9zpq72sip5jlbzmn"))

(define rust-rustls-0.16.0
  (crate-source "rustls" "0.16.0"
                "17n0fx3fpkg4fhpdplrdhkissnl003kj90vzbqag11vkpyqihnmj"))

(define rust-rustls-0.19.1
  (crate-source "rustls" "0.19.1"
                "1mx6nzbplydy9khll4clsl35m6c1a2cgz9czr74swfgfzrsvdv9m"))

(define rust-rustls-0.21.12
  (crate-source "rustls" "0.21.12"
                "0gjdg2a9r81sdwkyw3n5yfbkrr6p9gyk3xr2kcsr3cs83x6s2miz"))

(define rust-rustls-webpki-0.101.7
  (crate-source "rustls-webpki" "0.101.7"
                "0rapfhpkqp75552i8r0y7f4vq7csb4k7gjjans0df73sxv8paqlb"))

(define rust-rustversion-1.0.22
  (crate-source "rustversion" "1.0.22"
                "0vfl70jhv72scd9rfqgr2n11m5i9l1acnk684m2w83w0zbqdx75k"))

(define rust-ryu-1.0.23
  (crate-source "ryu" "1.0.23"
                "0zs70sg00l2fb9jwrf6cbkdyscjs53anrvai2hf7npyyfi5blx4p"))

(define rust-same-file-1.0.6
  (crate-source "same-file" "1.0.6"
                "00h5j1w87dmhnvbv9l8bic3y7xxsnjmssvifw2ayvgx9mb1ivz4k"))

(define rust-scopeguard-1.2.0
  (crate-source "scopeguard" "1.2.0"
                "0jcz9sd47zlsgcnm1hdw0664krxwb5gczlif4qngj2aif8vky54l"))

(define rust-sct-0.6.1
  (crate-source "sct" "0.6.1"
                "1ki8qa7yf4d9i4ynsfvwwkpnnqw0m8ayx0jva4w9zrp0k0wbhqmk"))

(define rust-sct-0.7.1
  (crate-source "sct" "0.7.1"
                "056lmi2xkzdg1dbai6ha3n57s18cbip4pnmpdhyljli3m99n216s"))

(define rust-secp256k1-0.20.3
  (crate-source "secp256k1" "0.20.3"
                "02kxhfgy85zg7w2yyvnzrr7myk1mckvg99z6pbazxl1nwvm3rl4p"))

(define rust-secp256k1-0.29.1
  (crate-source "secp256k1" "0.29.1"
                "04w122fb3mnyphkrl3z64asqq9j6qjygrzzh4hbnwmnlr5dk2rcl"))

(define rust-secp256k1-sys-0.4.2
  (crate-source "secp256k1-sys" "0.4.2"
                "0dk0as7qdlvg5vkcsihndzg1jgqb9amhwmz3xiip94fy7ibs4zcm"))

(define rust-secp256k1-sys-0.10.1
  (crate-source "secp256k1-sys" "0.10.1"
                "1n81a1qhwxncvkv38bw36xwfjlipkb31f2jk435shfix6f17hf6l"))

(define rust-secp256k1-zkp-0.11.0
  (crate-source "secp256k1-zkp" "0.11.0"
                "1qvn7chwv3q5nrw8gqbr0kqgp74l7bgwa946bybsxd8263nlm92j"))

(define rust-secp256k1-zkp-sys-0.10.1
  (crate-source "secp256k1-zkp-sys" "0.10.1"
                "0m0n3ni4i2h8ya8d1q38gh6mkm90mgqf92krgzh24fhl1cnqpw2p"))

(define rust-semver-0.9.0
  (crate-source "semver" "0.9.0"
                "00q4lkcj0rrgbhviv9sd4p6qmdsipkwkbra7rh11jrhq5kpvjzhx"))

(define rust-semver-1.0.27
  (crate-source "semver" "1.0.27"
                "1qmi3akfrnqc2hfkdgcxhld5bv961wbk8my3ascv5068mc5fnryp"))

(define rust-semver-parser-0.7.0
  (crate-source "semver-parser" "0.7.0"
                "18vhypw6zgccnrlm5ps1pwa0khz7ry927iznpr88b87cagr1v2iq"))

(define rust-serde-1.0.228
  (crate-source "serde" "1.0.228"
                "17mf4hhjxv5m90g42wmlbc61hdhlm6j9hwfkpcnd72rpgzm993ls"))

(define rust-serde-core-1.0.228
  (crate-source "serde_core" "1.0.228"
                "1bb7id2xwx8izq50098s5j2sqrrvk31jbbrjqygyan6ask3qbls1"))

(define rust-serde-derive-1.0.228
  (crate-source "serde_derive" "1.0.228"
                "0y8xm7fvmr2kjcd029g9fijpndh8csv5m20g4bd76w8qschg4h6m"))

(define rust-serde-json-1.0.149
  (crate-source "serde_json" "1.0.149"
                "11jdx4vilzrjjd1dpgy67x5lgzr0laplz30dhv75lnf5ffa07z43"))

(define rust-serde-spanned-0.6.9
  (crate-source "serde_spanned" "0.6.9"
                "18vmxq6qfrm110caszxrzibjhy2s54n1g5w1bshxq9kjmz7y0hdz"))

(define rust-serde-urlencoded-0.7.1
  (crate-source "serde_urlencoded" "0.7.1"
                "1zgklbdaysj3230xivihs30qi5vkhigg323a9m62k8jwf4a1qjfk"))

(define rust-sha1-0.6.1
  (crate-source "sha1" "0.6.1"
                "0w1p0s9060cv1vlgfa5c93kjksmvzjjc8j780lns3jj5fk4hbnn1"))

(define rust-sha1-smol-1.0.1
  (crate-source "sha1_smol" "1.0.1"
                "0pbh2xjfnzgblws3hims0ib5bphv7r5rfdpizyh51vnzvnribymv"))

(define rust-sharded-slab-0.1.7
  (crate-source "sharded-slab" "0.1.7"
                "1xipjr4nqsgw34k7a2cgj9zaasl2ds6jwn89886kww93d32a637l"))

(define rust-shlex-1.3.0
  (crate-source "shlex" "1.3.0"
                "0r1y6bv26c1scpxvhg2cabimrmwgbp4p3wy6syj9n0c4s3q2znhg"))

(define rust-signal-hook-0.4.3
  (crate-source "signal-hook" "0.4.3"
                "13pv6n4sacdh8dr8i9s5gi0ahp62xqk9bkkxlbsgk7sglyfp0mrv"))

(define rust-signal-hook-registry-1.4.8
  (crate-source "signal-hook-registry" "1.4.8"
                "06vc7pmnki6lmxar3z31gkyg9cw7py5x9g7px70gy2hil75nkny4"))

(define rust-simd-adler32-0.3.8
  (crate-source "simd-adler32" "0.3.8"
                "18lx2gdgislabbvlgw5q3j5ssrr77v8kmkrxaanp3liimp2sc873"))

(define rust-slab-0.4.12
  (crate-source "slab" "0.4.12"
                "1xcwik6s6zbd3lf51kkrcicdq2j4c1fw0yjdai2apy9467i0sy8c"))

(define rust-smallvec-1.15.1
  (crate-source "smallvec" "1.15.1"
                "00xxdxxpgyq5vjnpljvkmy99xij5rxgh913ii1v16kzynnivgcb7"))

(define rust-socket2-0.5.10
  (crate-source "socket2" "0.5.10"
                "0y067ki5q946w91xlz2sb175pnfazizva6fi3kfp639mxnmpc8z2"))

(define rust-socket2-0.6.3
  (crate-source "socket2" "0.6.3"
                "0gkjjcyn69hqhhlh5kl8byk5m0d7hyrp2aqwzbs3d33q208nwxis"))

(define rust-socks-0.3.4
  (crate-source "socks" "0.3.4"
                "12ymihhib0zybm6n4mrvh39hj1dm0ya8mqnqdly63079kayxphzh"))

(define rust-spin-0.5.2
  (crate-source "spin" "0.5.2"
                "0b84m6dbzrwf2kxylnw82d3dr8w06av7rfkr8s85fb5f43rwyqvf"))

(define rust-stable-deref-trait-1.2.1
  (crate-source "stable_deref_trait" "1.2.1"
                "15h5h73ppqyhdhx6ywxfj88azmrpml9gl6zp3pwy2malqa6vxqkc"))

(define rust-standback-0.2.17
  (crate-source "standback" "0.2.17"
                "1zr8zy3kzryaggz3k0j4135m3zbd31pyqmja8cyj8yp07mpzn4z1"))

(define rust-stderrlog-0.6.0
  (crate-source "stderrlog" "0.6.0"
                "0syw0ypmd5b8a9kpj3nm1q9z8lr3glb0wxnn69yv2alr5xvi1jb1"))

(define rust-stdweb-0.4.20
  (crate-source "stdweb" "0.4.20"
                "1md14n9rzxzdskz3hpgln8vxfwqsw2cswc0f5nslh4r82rmlj8nh"))

(define rust-stdweb-derive-0.5.3
  (crate-source "stdweb-derive" "0.5.3"
                "1vsh7g0gaxn4kxqq3knhymdn02p2pfxmnd2j0vplpj6c1yj60yn8"))

(define rust-stdweb-internal-macros-0.2.9
  (crate-source "stdweb-internal-macros" "0.2.9"
                "049fq8fl5ny9l5if2qv7kxwng7g6ns95h4fbm3zx360dmpv5zyjq"))

(define rust-stdweb-internal-runtime-0.1.5
  (crate-source "stdweb-internal-runtime" "0.1.5"
                "1h0nkppb4r8dbrbms2hw9n5xdcs392m0r5hj3b6lsx3h6fx02dr1"))

(define rust-strsim-0.8.0
  (crate-source "strsim" "0.8.0"
                "0sjsm7hrvjdifz661pjxq5w4hf190hx53fra8dfvamacvff139cf"))

(define rust-syn-1.0.109
  (crate-source "syn" "1.0.109"
                "0ds2if4600bd59wsv7jjgfkayfzy3hnazs394kz6zdkmna8l3dkj"))

(define rust-syn-2.0.117
  (crate-source "syn" "2.0.117"
                "16cv7c0wbn8amxc54n4w15kxlx5ypdmla8s0gxr2l7bv7s0bhrg6"))

(define rust-sync-wrapper-0.1.2
  (crate-source "sync_wrapper" "0.1.2"
                "0q01lyj0gr9a93n10nxsn8lwbzq97jqd6b768x17c8f7v7gccir0"))

(define rust-synstructure-0.13.2
  (crate-source "synstructure" "0.13.2"
                "1lh9lx3r3jb18f8sbj29am5hm9jymvbwh6jb1izsnnxgvgrp12kj"))

(define rust-sysconf-0.3.4
  (crate-source "sysconf" "0.3.4"
                "18xy96c2qq2i4x8kmxac97g2hpbr1wpsrxsyl2v4jpsk8mfkzsar"))

(define rust-system-configuration-0.5.1
  (crate-source "system-configuration" "0.5.1"
                "1rz0r30xn7fiyqay2dvzfy56cvaa3km74hnbz2d72p97bkf3lfms"))

(define rust-system-configuration-sys-0.5.0
  (crate-source "system-configuration-sys" "0.5.0"
                "1jckxvdr37bay3i9v52izgy52dg690x5xfg3hd394sv2xf4b2px7"))

(define rust-system-deps-6.2.2
  (crate-source "system-deps" "6.2.2"
                "0j93ryw031n3h8b0nfpj5xwh3ify636xmv8kxianvlyyipmkbrd3"))

(define rust-tar-0.4.45
  (crate-source "tar" "0.4.45"
                "0wq90hif25348zrvmk88q01g8aj8v8pla7f1vxgsf7x2frj2ls92"))

(define rust-target-lexicon-0.12.16
  (crate-source "target-lexicon" "0.12.16"
                "1cg3bnx1gdkdr5hac1hzxy64fhw4g7dqkd0n3dxy5lfngpr1mi31"))

(define rust-tempfile-3.26.0
  (crate-source "tempfile" "3.26.0"
                "182lfcv9d5w9349i0rjlgn4431k2m3yqfn9ls84p9d3ifxv2r9w2"))

(define rust-termcolor-1.1.3
  (crate-source "termcolor" "1.1.3"
                "0mbpflskhnz3jf312k50vn0hqbql8ga2rk0k79pkgchip4q4vcms"))

(define rust-textwrap-0.11.0
  (crate-source "textwrap" "0.11.0"
                "0q5hky03ik3y50s9sz25r438bc4nwhqc6dqwynv4wylc807n29nk"))

(define rust-thiserror-1.0.69
  (crate-source "thiserror" "1.0.69"
                "0lizjay08agcr5hs9yfzzj6axs53a2rgx070a1dsi3jpkcrzbamn"))

(define rust-thiserror-2.0.18
  (crate-source "thiserror" "2.0.18"
                "1i7vcmw9900bvsmay7mww04ahahab7wmr8s925xc083rpjybb222"))

(define rust-thiserror-impl-1.0.69
  (crate-source "thiserror-impl" "1.0.69"
                "1h84fmn2nai41cxbhk6pqf46bxqq1b344v8yz089w1chzi76rvjg"))

(define rust-thiserror-impl-2.0.18
  (crate-source "thiserror-impl" "2.0.18"
                "1mf1vrbbimj1g6dvhdgzjmn6q09yflz2b92zs1j9n3k7cxzyxi7b"))

(define rust-thread-local-1.1.9
  (crate-source "thread_local" "1.1.9"
                "1191jvl8d63agnq06pcnarivf63qzgpws5xa33hgc92gjjj4c0pn"))

(define rust-tikv-jemalloc-sys-0.6.1+5.3.0-1-ge13ca993e8ccb9ba9847cc330696e02839f328f7
  (crate-source "tikv-jemalloc-sys"
                "0.6.1+5.3.0-1-ge13ca993e8ccb9ba9847cc330696e02839f328f7"
                "0frahmfl05hppiy1sz9g14qb5jv2q4wr323d83xcx8l6mfrab2nd"))

(define rust-tikv-jemallocator-0.6.1
  (crate-source "tikv-jemallocator" "0.6.1"
                "0fh55m13396lii5wj69qh547fq9n2k7r3cczwrkhaklmgwrb8n83"))

(define rust-time-0.2.27
  (crate-source "time" "0.2.27"
                "0hm209d078jfgxzjhi5xqim64q31rlj1h70zz57qbmpbirzsjlj7"))

(define rust-time-0.3.47
  (crate-source "time" "0.3.47"
                "0b7g9ly2iabrlgizliz6v5x23yq5d6bpp0mqz6407z1s526d8fvl"))

(define rust-time-core-0.1.8
  (crate-source "time-core" "0.1.8"
                "1jidl426mw48i7hjj4hs9vxgd9lwqq4vyalm4q8d7y4iwz7y353n"))

(define rust-time-macros-0.1.1
  (crate-source "time-macros" "0.1.1"
                "1wg24yxpxcfmim6dgblrf8p321m7cyxpdivzvp8bcb7i4rp9qzlm"))

(define rust-time-macros-0.2.27
  (crate-source "time-macros" "0.2.27"
                "058ja265waq275wxvnfwavbz9r1hd4dgwpfn7a1a9a70l32y8w1f"))

(define rust-time-macros-impl-0.1.2
  (crate-source "time-macros-impl" "0.1.2"
                "0bs8xc3qbndk4nw6vwnmh5bwail6vwji4hd1aqzly6a33cd18g7x"))

(define rust-tiny-http-0.12.0
  (crate-source "tiny_http" "0.12.0"
                "10nw9kk2i2aq4l4csy0825qkq0l66f9mz2c1n57yg8hkckgib69q"))

(define rust-tinystr-0.8.2
  (crate-source "tinystr" "0.8.2"
                "0sa8z88axdsf088hgw5p4xcyi6g3w3sgbb6qdp81bph9bk2fkls2"))

(define rust-tinytemplate-1.2.1
  (crate-source "tinytemplate" "1.2.1"
                "1g5n77cqkdh9hy75zdb01adxn45mkh9y40wdr7l68xpz35gnnkdy"))

(define rust-tinyvec-1.10.0
  (crate-source "tinyvec" "1.10.0"
                "1yhk0qdqyiaa4v2j9h8pzax5gxgwpz4da0lcphfil6g6pk1zv9dz"))

(define rust-tinyvec-macros-0.1.1
  (crate-source "tinyvec_macros" "0.1.1"
                "081gag86208sc3y6sdkshgw3vysm5d34p431dzw0bshz66ncng0z"))

(define rust-tokio-1.52.0
  (crate-source "tokio" "1.52.0"
                "0xnpygq9578c8rqjgkj5bj8pgfx9zj337kvk3v4kigqwkgska4d9"))

(define rust-tokio-io-timeout-1.2.1
  (crate-source "tokio-io-timeout" "1.2.1"
                "0xhvv9fj01rhhnsl7bp4cy8hsz182hhfg8prsbnkz47fv6c63n0b"))

(define rust-tokio-macros-2.7.0
  (crate-source "tokio-macros" "2.7.0"
                "15m4f37mdafs0gg36sh0rskm1i768lb7zmp8bw67kaxr3avnqniq"))

(define rust-tokio-stream-0.1.18
  (crate-source "tokio-stream" "0.1.18"
                "0w3cj33605ab58wqd382gnla5pnd9hnr00xgg333np5bka04knij"))

(define rust-tokio-util-0.7.18
  (crate-source "tokio-util" "0.7.18"
                "1600rd47pylwn7cap1k7s5nvdaa9j7w8kqigzp1qy7mh0p4cxscs"))

(define rust-toml-0.8.23
  (crate-source "toml" "0.8.23"
                "0qnkrq4lm2sdhp3l6cb6f26i8zbnhqb7mhbmksd550wxdfcyn6yw"))

(define rust-toml-datetime-0.6.11
  (crate-source "toml_datetime" "0.6.11"
                "077ix2hb1dcya49hmi1avalwbixmrs75zgzb3b2i7g2gizwdmk92"))

(define rust-toml-edit-0.22.27
  (crate-source "toml_edit" "0.22.27"
                "16l15xm40404asih8vyjvnka9g0xs9i4hfb6ry3ph9g419k8rzj1"))

(define rust-tonic-0.9.2
  (crate-source "tonic" "0.9.2"
                "0nlx35lvah5hdcp6lg1d6dlprq0zz8ijj6f727szfcv479m6d0ih"))

(define rust-tower-0.4.13
  (crate-source "tower" "0.4.13"
                "073wncyqav4sak1p755hf6vl66njgfc1z1g1di9rxx3cvvh9pymq"))

(define rust-tower-layer-0.3.3
  (crate-source "tower-layer" "0.3.3"
                "03kq92fdzxin51w8iqix06dcfgydyvx7yr6izjq0p626v9n2l70j"))

(define rust-tower-service-0.3.3
  (crate-source "tower-service" "0.3.3"
                "1hzfkvkci33ra94xjx64vv3pp0sq346w06fpkcdwjcid7zhvdycd"))

(define rust-tracing-0.1.44
  (crate-source "tracing" "0.1.44"
                "006ilqkg1lmfdh3xhg3z762izfwmxcvz0w7m4qx2qajbz9i1drv3"))

(define rust-tracing-attributes-0.1.31
  (crate-source "tracing-attributes" "0.1.31"
                "1np8d77shfvz0n7camx2bsf1qw0zg331lra0hxb4cdwnxjjwz43l"))

(define rust-tracing-core-0.1.36
  (crate-source "tracing-core" "0.1.36"
                "16mpbz6p8vd6j7sf925k9k8wzvm9vdfsjbynbmaxxyq6v7wwm5yv"))

(define rust-tracing-log-0.1.4
  (crate-source "tracing-log" "0.1.4"
                "1wmxawaz94sk52i4vs2wg5d5clyks972rqskrvc93rxl14ki2lgp"))

(define rust-tracing-opentelemetry-0.21.0
  (crate-source "tracing-opentelemetry" "0.21.0"
                "1j6kzqphczra4q7vz0wdb0zkqyfb6s81cgsyiz1dsa3qcrmpqckm"))

(define rust-tracing-subscriber-0.3.22
  (crate-source "tracing-subscriber" "0.3.22"
                "07hz575a0p1c2i4xw3gs3hkrykhndnkbfhyqdwjhvayx4ww18c1g"))

(define rust-try-lock-0.2.5
  (crate-source "try-lock" "0.2.5"
                "0jqijrrvm1pyq34zn1jmy2vihd4jcrjlvsh4alkjahhssjnsn8g4"))

(define rust-unicode-bidi-0.3.18
  (crate-source "unicode-bidi" "0.3.18"
                "1xcxwbsqa24b8vfchhzyyzgj0l6bn51ib5v8j6krha0m77dva72w"))

(define rust-unicode-ident-1.0.24
  (crate-source "unicode-ident" "1.0.24"
                "0xfs8y1g7syl2iykji8zk5hgfi5jw819f5zsrbaxmlzwsly33r76"))

(define rust-unicode-normalization-0.1.25
  (crate-source "unicode-normalization" "0.1.25"
                "1s76dcrxw7vs32yhpi0p074apdc3s7lak7809f3qvclwij3zdm2z"))

(define rust-unicode-width-0.1.14
  (crate-source "unicode-width" "0.1.14"
                "1bzn2zv0gp8xxbxbhifw778a7fc93pa6a1kj24jgg9msj07f7mkx"))

(define rust-unicode-xid-0.2.6
  (crate-source "unicode-xid" "0.2.6"
                "0lzqaky89fq0bcrh6jj6bhlz37scfd8c7dsj5dq7y32if56c1hgb"))

(define rust-untrusted-0.7.1
  (crate-source "untrusted" "0.7.1"
                "0jkbqaj9d3v5a91pp3wp9mffvng1nhycx6sh4qkdd9qyr62ccmm1"))

(define rust-untrusted-0.9.0
  (crate-source "untrusted" "0.9.0"
                "1ha7ib98vkc538x0z60gfn0fc5whqdd85mb87dvisdcaifi6vjwf"))

(define rust-ureq-1.5.5
  (crate-source "ureq" "1.5.5"
                "0wdakplwjjya6m95z42pci8m63ddx913rd92kzh8l8ar5ly0d2rb"))

(define rust-ureq-3.2.0
  (crate-source "ureq" "3.2.0"
                "1z11gb6bmaq3h0qncrknmkc1pqdkck6d7rx7ybnwz1avawl7mjgx"))

(define rust-ureq-proto-0.5.3
  (crate-source "ureq-proto" "0.5.3"
                "0vzdcxabp5qs1b5mhsjb94mh82m12n40csm46icvwcphkpx9w7yq"))

(define rust-url-2.5.8
  (crate-source "url" "2.5.8"
                "1v8f7nx3hpr1qh76if0a04sj08k86amsq4h8cvpw6wvk76jahrzz"))

(define rust-urlencoding-2.1.3
  (crate-source "urlencoding" "2.1.3"
                "1nj99jp37k47n0hvaz5fvz7z6jd0sb4ppvfy3nphr1zbnyixpy6s"))

(define rust-utf-8-0.7.6
  (crate-source "utf-8" "0.7.6"
                "1a9ns3fvgird0snjkd3wbdhwd3zdpc2h5gpyybrfr6ra5pkqxk09"))

(define rust-utf8-iter-1.0.4
  (crate-source "utf8_iter" "1.0.4"
                "1gmna9flnj8dbyd8ba17zigrp9c4c3zclngf5lnb5yvz1ri41hdn"))

(define rust-valuable-0.1.1
  (crate-source "valuable" "0.1.1"
                "0r9srp55v7g27s5bg7a2m095fzckrcdca5maih6dy9bay6fflwxs"))

(define rust-vcpkg-0.2.15
  (crate-source "vcpkg" "0.2.15"
                "09i4nf5y8lig6xgj3f7fyrvzd3nlaw4znrihw8psidvv5yk4xkdc"))

(define rust-vec-map-0.8.2
  (crate-source "vec_map" "0.8.2"
                "1481w9g1dw9rxp3l6snkdqihzyrd2f8vispzqmwjwsdyhw8xzggi"))

(define rust-version-compare-0.2.1
  (crate-source "version-compare" "0.2.1"
                "03nziqxwnxlizl42cwsx33vi5xd2cf2jnszhh9rzay7g6xl8bhh3"))

(define rust-version-check-0.9.5
  (crate-source "version_check" "0.9.5"
                "0nhhi4i5x89gm911azqbn7avs9mdacw2i3vcz3cnmz3mv4rqz4hb"))

(define rust-walkdir-2.5.0
  (crate-source "walkdir" "2.5.0"
                "0jsy7a710qv8gld5957ybrnc07gavppp963gs32xk4ag8130jy99"))

(define rust-want-0.3.1
  (crate-source "want" "0.3.1"
                "03hbfrnvqqdchb5kgxyavb9jabwza0dmh2vw5kg0dq8rxl57d9xz"))

(define rust-wasi-0.11.1+wasi-snapshot-preview1
  (crate-source "wasi" "0.11.1+wasi-snapshot-preview1"
                "0jx49r7nbkbhyfrfyhz0bm4817yrnxgd3jiwwwfv0zl439jyrwyc"))

(define rust-wasip2-1.0.2+wasi-0.2.9
  (crate-source "wasip2" "1.0.2+wasi-0.2.9"
                "1xdw7v08jpfjdg94sp4lbdgzwa587m5ifpz6fpdnkh02kwizj5wm"))

(define rust-wasip3-0.4.0+wasi-0.3.0-rc-2026-01-06
  (crate-source "wasip3" "0.4.0+wasi-0.3.0-rc-2026-01-06"
                "19dc8p0y2mfrvgk3qw3c3240nfbylv22mvyxz84dqpgai2zzha2l"))

(define rust-wasm-bindgen-0.2.114
  (crate-source "wasm-bindgen" "0.2.114"
                "13nkhw552hpllrrmkd2x9y4bmcxr82kdpky2n667kqzcq6jzjck5"))

(define rust-wasm-bindgen-futures-0.4.64
  (crate-source "wasm-bindgen-futures" "0.4.64"
                "1f3xnr40wwims4zhvh119dhwmffz4h4x82cffi118ri878mm5ig9"))

(define rust-wasm-bindgen-macro-0.2.114
  (crate-source "wasm-bindgen-macro" "0.2.114"
                "1rhq9kkl7n0zjrag9p25xsi4aabpgfkyf02zn4xv6pqhrw7xb8hq"))

(define rust-wasm-bindgen-macro-support-0.2.114
  (crate-source "wasm-bindgen-macro-support" "0.2.114"
                "1qriqqjpn922kv5c7f7627fj823k5aifv06j2gvwsiy5map4rkh3"))

(define rust-wasm-bindgen-shared-0.2.114
  (crate-source "wasm-bindgen-shared" "0.2.114"
                "05lc6w64jxlk4wk8rjci4z61lhx2ams90la27a41gvi3qaw2d8vm"))

(define rust-wasm-encoder-0.244.0
  (crate-source "wasm-encoder" "0.244.0"
                "06c35kv4h42vk3k51xjz1x6hn3mqwfswycmr6ziky033zvr6a04r"))

(define rust-wasm-metadata-0.244.0
  (crate-source "wasm-metadata" "0.244.0"
                "02f9dhlnryd2l7zf03whlxai5sv26x4spfibjdvc3g9gd8z3a3mv"))

(define rust-wasmparser-0.244.0
  (crate-source "wasmparser" "0.244.0"
                "1zi821hrlsxfhn39nqpmgzc0wk7ax3dv6vrs5cw6kb0v5v3hgf27"))

(define rust-web-sys-0.3.91
  (crate-source "web-sys" "0.3.91"
                "1y91r8f4dy4iqgrr03swdzqffz6wmllrgninp8kgpaq4n5xs2jw5"))

(define rust-webpki-0.21.4
  (crate-source "webpki" "0.21.4"
                "1sm4i8c5bw3bdhi7mjk0wpvwx55hvsmyn0k2lpa4cb161038rqxq"))

(define rust-webpki-roots-0.19.0
  (crate-source "webpki-roots" "0.19.0"
                "0fapdqwbfv0kncplpvbgnr0bjd5a9krlpij9jdzk0mvaa6vz9vzq"))

(define rust-webpki-roots-0.21.1
  (crate-source "webpki-roots" "0.21.1"
                "0h49lkr7hrxpyr0xg1nph4m3v1l6rhg8ax9n8msvfwz48hsibgma"))

(define rust-webpki-roots-0.25.4
  (crate-source "webpki-roots" "0.25.4"
                "1qgqa615gc1cgklls4bkjp9jv9pvv3jnl82lc6wd7dkximywa82z"))

(define rust-which-3.1.1
  (crate-source "which" "3.1.1"
                "094pw9pi48szshn9ln69z2kg7syq1jp80h5ps1qncbsaw4d0f4fh"))

(define rust-which-4.4.2
  (crate-source "which" "4.4.2"
                "1ixzmx3svsv5hbdvd8vdhd3qwvf6ns8jdpif1wmwsy10k90j9fl7"))

(define rust-winapi-0.2.8
  (crate-source "winapi" "0.2.8"
                "0yh816lh6lf56dpsgxy189c2ai1z3j8mw9si6izqb6wsjkbcjz8n"))

(define rust-winapi-0.3.9
  (crate-source "winapi" "0.3.9"
                "06gl025x418lchw1wxj64ycr7gha83m44cjr5sarhynd9xkrm0sw"))

(define rust-winapi-build-0.1.1
  (crate-source "winapi-build" "0.1.1"
                "1g4rqsgjky0a7530qajn2bbfcrl2v0zb39idgdws9b1l7gp5wc9d"))

(define rust-winapi-i686-pc-windows-gnu-0.4.0
  (crate-source "winapi-i686-pc-windows-gnu" "0.4.0"
                "1dmpa6mvcvzz16zg6d5vrfy4bxgg541wxrcip7cnshi06v38ffxc"))

(define rust-winapi-util-0.1.11
  (crate-source "winapi-util" "0.1.11"
                "08hdl7mkll7pz8whg869h58c1r9y7in0w0pk8fm24qc77k0b39y2"))

(define rust-winapi-x86-64-pc-windows-gnu-0.4.0
  (crate-source "winapi-x86_64-pc-windows-gnu" "0.4.0"
                "0gqq64czqb64kskjryj8isp62m2sgvx25yyj3kpc2myh85w24bki"))

(define rust-windows-core-0.62.2
  (crate-source "windows-core" "0.62.2"
                "1swxpv1a8qvn3bkxv8cn663238h2jccq35ff3nsj61jdsca3ms5q"))

(define rust-windows-implement-0.60.2
  (crate-source "windows-implement" "0.60.2"
                "1psxhmklzcf3wjs4b8qb42qb6znvc142cb5pa74rsyxm1822wgh5"))

(define rust-windows-interface-0.59.3
  (crate-source "windows-interface" "0.59.3"
                "0n73cwrn4247d0axrk7gjp08p34x1723483jxjxjdfkh4m56qc9z"))

(define rust-windows-link-0.2.1
  (crate-source "windows-link" "0.2.1"
                "1rag186yfr3xx7piv5rg8b6im2dwcf8zldiflvb22xbzwli5507h"))

(define rust-windows-result-0.4.1
  (crate-source "windows-result" "0.4.1"
                "1d9yhmrmmfqh56zlj751s5wfm9a2aa7az9rd7nn5027nxa4zm0bp"))

(define rust-windows-strings-0.5.1
  (crate-source "windows-strings" "0.5.1"
                "14bhng9jqv4fyl7lqjz3az7vzh8pw0w4am49fsqgcz67d67x0dvq"))

(define rust-windows-sys-0.48.0
  (crate-source "windows-sys" "0.48.0"
                "1aan23v5gs7gya1lc46hqn9mdh8yph3fhxmhxlw36pn6pqc28zb7"))

(define rust-windows-sys-0.52.0
  (crate-source "windows-sys" "0.52.0"
                "0gd3v4ji88490zgb6b5mq5zgbvwv7zx1ibn8v3x83rwcdbryaar8"))

(define rust-windows-sys-0.59.0
  (crate-source "windows-sys" "0.59.0"
                "0fw5672ziw8b3zpmnbp9pdv1famk74f1l9fcbc3zsrzdg56vqf0y"))

(define rust-windows-sys-0.61.2
  (crate-source "windows-sys" "0.61.2"
                "1z7k3y9b6b5h52kid57lvmvm05362zv1v8w0gc7xyv5xphlp44xf"))

(define rust-windows-targets-0.48.5
  (crate-source "windows-targets" "0.48.5"
                "034ljxqshifs1lan89xwpcy1hp0lhdh4b5n0d2z4fwjx2piacbws"))

(define rust-windows-targets-0.52.6
  (crate-source "windows-targets" "0.52.6"
                "0wwrx625nwlfp7k93r2rra568gad1mwd888h1jwnl0vfg5r4ywlv"))

(define rust-windows-aarch64-gnullvm-0.48.5
  (crate-source "windows_aarch64_gnullvm" "0.48.5"
                "1n05v7qblg1ci3i567inc7xrkmywczxrs1z3lj3rkkxw18py6f1b"))

(define rust-windows-aarch64-gnullvm-0.52.6
  (crate-source "windows_aarch64_gnullvm" "0.52.6"
                "1lrcq38cr2arvmz19v32qaggvj8bh1640mdm9c2fr877h0hn591j"))

(define rust-windows-aarch64-msvc-0.48.5
  (crate-source "windows_aarch64_msvc" "0.48.5"
                "1g5l4ry968p73g6bg6jgyvy9lb8fyhcs54067yzxpcpkf44k2dfw"))

(define rust-windows-aarch64-msvc-0.52.6
  (crate-source "windows_aarch64_msvc" "0.52.6"
                "0sfl0nysnz32yyfh773hpi49b1q700ah6y7sacmjbqjjn5xjmv09"))

(define rust-windows-i686-gnu-0.48.5
  (crate-source "windows_i686_gnu" "0.48.5"
                "0gklnglwd9ilqx7ac3cn8hbhkraqisd0n83jxzf9837nvvkiand7"))

(define rust-windows-i686-gnu-0.52.6
  (crate-source "windows_i686_gnu" "0.52.6"
                "02zspglbykh1jh9pi7gn8g1f97jh1rrccni9ivmrfbl0mgamm6wf"))

(define rust-windows-i686-gnullvm-0.52.6
  (crate-source "windows_i686_gnullvm" "0.52.6"
                "0rpdx1537mw6slcpqa0rm3qixmsb79nbhqy5fsm3q2q9ik9m5vhf"))

(define rust-windows-i686-msvc-0.48.5
  (crate-source "windows_i686_msvc" "0.48.5"
                "01m4rik437dl9rdf0ndnm2syh10hizvq0dajdkv2fjqcywrw4mcg"))

(define rust-windows-i686-msvc-0.52.6
  (crate-source "windows_i686_msvc" "0.52.6"
                "0rkcqmp4zzmfvrrrx01260q3xkpzi6fzi2x2pgdcdry50ny4h294"))

(define rust-windows-x86-64-gnu-0.48.5
  (crate-source "windows_x86_64_gnu" "0.48.5"
                "13kiqqcvz2vnyxzydjh73hwgigsdr2z1xpzx313kxll34nyhmm2k"))

(define rust-windows-x86-64-gnu-0.52.6
  (crate-source "windows_x86_64_gnu" "0.52.6"
                "0y0sifqcb56a56mvn7xjgs8g43p33mfqkd8wj1yhrgxzma05qyhl"))

(define rust-windows-x86-64-gnullvm-0.48.5
  (crate-source "windows_x86_64_gnullvm" "0.48.5"
                "1k24810wfbgz8k48c2yknqjmiigmql6kk3knmddkv8k8g1v54yqb"))

(define rust-windows-x86-64-gnullvm-0.52.6
  (crate-source "windows_x86_64_gnullvm" "0.52.6"
                "03gda7zjx1qh8k9nnlgb7m3w3s1xkysg55hkd1wjch8pqhyv5m94"))

(define rust-windows-x86-64-msvc-0.48.5
  (crate-source "windows_x86_64_msvc" "0.48.5"
                "0f4mdp895kkjh9zv8dxvn4pc10xr7839lf5pa9l0193i2pkgr57d"))

(define rust-windows-x86-64-msvc-0.52.6
  (crate-source "windows_x86_64_msvc" "0.52.6"
                "1v7rb5cibyzx8vak29pdrk8nx9hycsjs4w0jgms08qk49jl6v7sq"))

(define rust-winnow-0.7.14
  (crate-source "winnow" "0.7.14"
                "0a88ahjqhyn2ln1yplq2xsigm09kxqkdkkk2c2mfxkbzszln8lss"))

(define rust-winreg-0.50.0
  (crate-source "winreg" "0.50.0"
                "1cddmp929k882mdh6i9f2as848f13qqna6czwsqzkh1pqnr5fkjj"))

(define rust-wit-bindgen-0.51.0
  (crate-source "wit-bindgen" "0.51.0"
                "19fazgch8sq5cvjv3ynhhfh5d5x08jq2pkw8jfb05vbcyqcr496p"))

(define rust-wit-bindgen-core-0.51.0
  (crate-source "wit-bindgen-core" "0.51.0"
                "1p2jszqsqbx8k7y8nwvxg65wqzxjm048ba5phaq8r9iy9ildwqga"))

(define rust-wit-bindgen-rust-0.51.0
  (crate-source "wit-bindgen-rust" "0.51.0"
                "08bzn5fsvkb9x9wyvyx98qglknj2075xk1n7c5jxv15jykh6didp"))

(define rust-wit-bindgen-rust-macro-0.51.0
  (crate-source "wit-bindgen-rust-macro" "0.51.0"
                "0ymizapzv2id89igxsz2n587y2hlfypf6n8kyp68x976fzyrn3qc"))

(define rust-wit-component-0.244.0
  (crate-source "wit-component" "0.244.0"
                "1clwxgsgdns3zj2fqnrjcp8y5gazwfa1k0sy5cbk0fsmx4hflrlx"))

(define rust-wit-parser-0.244.0
  (crate-source "wit-parser" "0.244.0"
                "0dm7avvdxryxd5b02l0g5h6933z1cw5z0d4wynvq2cywq55srj7c"))

(define rust-writeable-0.6.2
  (crate-source "writeable" "0.6.2"
                "1fg08y97n6vk7l0rnjggw3xyrii6dcqg54wqaxldrlk98zdy1pcy"))

(define rust-xattr-1.6.1
  (crate-source "xattr" "1.6.1"
                "0ml1mb43gqasawillql6b344m0zgq8mz0isi11wj8vbg43a5mr1j"))

(define rust-yoke-0.8.1
  (crate-source "yoke" "0.8.1"
                "0m29dm0bf5iakxgma0bj6dbmc3b8qi9b1vaw9sa76kdqmz3fbmkj"))

(define rust-yoke-derive-0.8.1
  (crate-source "yoke-derive" "0.8.1"
                "0pbyja133jnng4mrhimzdq4a0y26421g734ybgz8wsgbfhl0andn"))

(define rust-zerocopy-0.8.40
  (crate-source "zerocopy" "0.8.40"
                "1r9j2mlb54q1l9pgall3mk0gg6cprhdncvbbgsgxnxmmj3jcd2d7"))

(define rust-zerocopy-derive-0.8.40
  (crate-source "zerocopy-derive" "0.8.40"
                "0lsrhg5nvf0c40z644a014l2nrvh7xw0ff3i9744k9vif2d4hp7n"))

(define rust-zerofrom-0.1.6
  (crate-source "zerofrom" "0.1.6"
                "19dyky67zkjichsb7ykhv0aqws3q0jfvzww76l66c19y6gh45k2h"))

(define rust-zerofrom-derive-0.1.6
  (crate-source "zerofrom-derive" "0.1.6"
                "00l5niw7c1b0lf1vhvajpjmcnbdp2vn96jg4nmkhq2db0rp5s7np"))

(define rust-zeromq-src-0.2.6+4.3.4
  (crate-source "zeromq-src" "0.2.6+4.3.4"
                "02qnyiq40l5kbhk06dz83ap468jz03qvmd6zs1g5sdkh29vhn4pw"))

(define rust-zerotrie-0.2.3
  (crate-source "zerotrie" "0.2.3"
                "0lbqznlqazmrwwzslw0ci7p3pqxykrbfhq29npj0gmb2amxc2n9a"))

(define rust-zerovec-0.11.5
  (crate-source "zerovec" "0.11.5"
                "00m0p47k2g9mkv505hky5xh3r6ps7v8qc0dy4pspg542jj972a3c"))

(define rust-zerovec-derive-0.11.2
  (crate-source "zerovec-derive" "0.11.2"
                "1wsig4h5j7a1scd5hrlnragnazjny9qjc44hancb6p6a76ay7p7a"))

(define rust-zip-0.6.6
  (crate-source "zip" "0.6.6"
                "0qcjbqfvbwxi5g9wbymf2r05cvziic2qqj4xy64q3hp48vi980vn"))

(define rust-zmij-1.0.21
  (crate-source "zmij" "1.0.21"
                "1amb5i6gz7yjb0dnmz5y669674pqmwbj44p4yfxfv2ncgvk8x15q"))

(define rust-zmq-0.10.0
  (crate-source "zmq" "0.10.0"
                "1rrlj8sfac1wdiw1i1ich4f42v0qgn06lp2y7sdlmf0zazfr2c6x"))

(define rust-zmq-sys-0.12.0
  (crate-source "zmq-sys" "0.12.0"
                "0r68zl40j9vmkrlc2il0snx3n1il6v1q39jjarzlsjs9fbf530wf"))

(define rust-zstd-sys-2.0.16+zstd.1.5.7
  (crate-source "zstd-sys" "2.0.16+zstd.1.5.7"
                "0j1pd2iaqpvaxlgqmmijj68wma7xwdv9grrr63j873yw5ay9xqci"))


(define rust-bzip2-sys-0.1.13+1.0.8-unbundled
  (origin
    (inherit rust-bzip2-sys-0.1.13+1.0.8)
    (modules '((guix build utils)))
    (snippet '(begin
      (delete-file-recursively "bzip2-1.0.8")
      (with-output-to-file "build.rs"
        (lambda () (display "fn main() { println!(\"cargo:rustc-link-lib=bz2\"); }")))))))

(define rust-librocksdb-sys-0.17.3+10.4.2-unbundled
  (origin
    (inherit rust-librocksdb-sys-0.17.3+10.4.2)
    (modules '((guix build utils)))
    (snippet '(begin
      (delete-file-recursively "rocksdb")
      (delete-file-recursively "snappy")
      (substitute* "build.rs"
        (("if !Path::new\\(\"rocksdb/AUTHORS\"\\).exists\\(\\)")
         "if false"))))))

(define rust-libz-sys-1.1.24-unbundled
  (origin
    (inherit rust-libz-sys-1.1.24)
    (modules '((guix build utils)))
    (snippet '(begin
      (delete-file-recursively "src/zlib")
      (delete-file-recursively "src/zlib-ng")
      (with-output-to-file "build.rs"
        (lambda () (display "fn main() { println!(\"cargo:rustc-link-lib=z\"); }")))))))

(define rust-lz4-sys-1.11.1+lz4-1.10.0-unbundled
  (origin
    (inherit rust-lz4-sys-1.11.1+lz4-1.10.0)
    (modules '((guix build utils)))
    (snippet '(begin
      (delete-file-recursively "liblz4")
      (with-output-to-file "build.rs"
        (lambda () (display "fn main() { println!(\"cargo:rustc-link-lib=lz4\"); }")))))))

(define rust-secp256k1-sys-0.4.2-unbundled
  (origin
    (inherit rust-secp256k1-sys-0.4.2)
    (modules '((guix build utils)))
    (snippet '(begin (delete-file-recursively "depend")
      (with-output-to-file "build.rs"
        (lambda () (display "fn main() { println!(\"cargo:rustc-link-lib=static=secp256k1-rust-0.4.2\"); }")))))))

(define rust-secp256k1-sys-0.10.1-unbundled
  (origin
    (inherit rust-secp256k1-sys-0.10.1)
    (modules '((guix build utils)))
    (snippet '(begin (delete-file-recursively "depend")
      (with-output-to-file "build.rs"
        (lambda () (display "fn main() { println!(\"cargo:rustc-link-lib=static=secp256k1-rust-0.10.1\"); }")))))))

(define rust-tikv-jemalloc-sys-0.6.1+5.3.0-1-ge13ca993e8ccb9ba9847cc330696e02839f328f7-unbundled
  (origin
    (inherit rust-tikv-jemalloc-sys-0.6.1+5.3.0-1-ge13ca993e8ccb9ba9847cc330696e02839f328f7)
    (modules '((guix build utils)))
    (snippet '(delete-file-recursively "jemalloc"))))

(define rust-zeromq-src-0.2.6+4.3.4-unbundled
  (origin
    (inherit rust-zeromq-src-0.2.6+4.3.4)
    (modules '((guix build utils)))
    (snippet '(delete-file-recursively "vendor"))))

(define rust-zmq-sys-0.12.0-unbundled
  (origin
    (inherit rust-zmq-sys-0.12.0)
    (modules '((guix build utils)))
    (snippet '(with-output-to-file "build/main.rs"
      (lambda () (display "fn main() { system_deps::Config::new().probe().unwrap(); }"))))))

(define rust-zstd-sys-2.0.16+zstd.1.5.7-unbundled
  (origin
    (inherit rust-zstd-sys-2.0.16+zstd.1.5.7)
    (modules '((guix build utils)))
    (snippet '(delete-file-recursively "zstd"))))

(define-cargo-inputs lookup-cargo-inputs
  (electrs => (list
    rust-addr2line-0.25.1
    rust-adler2-2.0.1
    rust-aho-corasick-1.1.4
    rust-alloca-0.4.0
    rust-android-system-properties-0.1.5
    rust-anes-0.1.6
    rust-ansi-term-0.12.1
    rust-anstyle-1.0.13
    rust-anyhow-1.0.102
    rust-arraydeque-0.5.1
    rust-arrayref-0.3.9
    rust-arrayvec-0.7.6
    rust-ascii-1.1.0
    rust-async-trait-0.1.89
    rust-atomic-waker-1.1.2
    rust-atty-0.2.14
    rust-autocfg-1.5.0
    rust-axum-0.6.20
    rust-axum-core-0.3.4
    rust-backtrace-0.3.76
    rust-base-x-0.2.11
    rust-base58ck-0.1.0
    rust-base64-0.10.1
    rust-base64-0.13.1
    rust-base64-0.21.7
    rust-base64-0.22.1
    rust-base64-compat-1.0.0
    rust-bech32-0.8.1
    rust-bech32-0.11.1
    rust-bincode-1.3.3
    rust-bindgen-0.72.1
    rust-bitcoin-0.27.1
    rust-bitcoin-0.32.8
    rust-bitcoin-internals-0.3.0
    rust-bitcoin-io-0.1.4
    rust-bitcoin-private-0.1.0
    rust-bitcoin-test-data-0.2.0
    rust-bitcoin-units-0.1.2
    rust-bitcoin-hashes-0.10.0
    rust-bitcoin-hashes-0.12.0
    rust-bitcoin-hashes-0.14.1
    rust-bitcoincore-rpc-0.19.0
    rust-bitcoincore-rpc-json-0.19.0
    rust-bitcoind-0.36.1
    rust-bitflags-1.3.2
    rust-bitflags-2.11.0
    rust-bumpalo-3.20.2
    rust-byteorder-1.5.0
    rust-bytes-1.11.1
    rust-bzip2-0.4.4
    rust-bzip2-sys-0.1.13+1.0.8-unbundled
    rust-cast-0.3.0
    rust-cc-1.2.56
    rust-cexpr-0.6.0
    rust-cfg-expr-0.15.8
    rust-cfg-if-1.0.4
    rust-chrono-0.4.44
    rust-chunked-transfer-1.5.0
    rust-ciborium-0.2.2
    rust-ciborium-io-0.2.2
    rust-ciborium-ll-0.2.2
    rust-clang-sys-1.8.1
    rust-clap-2.34.0
    rust-clap-4.5.60
    rust-clap-builder-4.5.60
    rust-clap-lex-1.0.0
    rust-const-fn-0.4.11
    rust-cookie-0.14.4
    rust-cookie-0.18.1
    rust-cookie-store-0.12.0
    rust-cookie-store-0.22.1
    rust-core-foundation-0.9.4
    rust-core-foundation-sys-0.8.7
    rust-corepc-client-0.10.0
    rust-corepc-node-0.10.1
    rust-corepc-types-0.10.1
    rust-crc32fast-1.5.0
    rust-criterion-0.8.2
    rust-criterion-plot-0.8.2
    rust-crossbeam-0.8.4
    rust-crossbeam-channel-0.5.15
    rust-crossbeam-deque-0.8.6
    rust-crossbeam-epoch-0.9.18
    rust-crossbeam-queue-0.3.12
    rust-crossbeam-utils-0.8.21
    rust-crunchy-0.2.4
    rust-deranged-0.5.8
    rust-dircpy-0.3.19
    rust-dirs-6.0.0
    rust-dirs-sys-0.5.0
    rust-discard-1.0.4
    rust-displaydoc-0.2.5
    rust-document-features-0.2.12
    rust-either-1.15.0
    rust-electrum-client-0.8.0.d379235
    rust-electrumd-0.1.0.9897271
    rust-elements-0.26.1
    rust-elementsd-0.11.0
    rust-encoding-rs-0.8.35
    rust-equivalent-1.0.2
    rust-errno-0.2.8
    rust-errno-0.3.14
    rust-errno-dragonfly-0.1.2
    rust-error-chain-0.12.4
    rust-fastrand-2.3.0
    rust-filetime-0.2.27
    rust-find-msvc-tools-0.1.9
    rust-flate2-1.1.9
    rust-fnv-1.0.7
    rust-foldhash-0.1.5
    rust-form-urlencoded-1.2.2
    rust-futures-channel-0.3.32
    rust-futures-core-0.3.32
    rust-futures-executor-0.3.32
    rust-futures-io-0.3.32
    rust-futures-macro-0.3.32
    rust-futures-sink-0.3.32
    rust-futures-task-0.3.32
    rust-futures-util-0.3.32
    rust-getrandom-0.2.17
    rust-getrandom-0.3.4
    rust-getrandom-0.4.1
    rust-gimli-0.32.3
    rust-glob-0.3.3
    rust-h2-0.3.27
    rust-half-2.7.1
    rust-hashbrown-0.12.3
    rust-hashbrown-0.15.5
    rust-hashbrown-0.16.1
    rust-heck-0.5.0
    rust-hermit-abi-0.1.19
    rust-hermit-abi-0.5.2
    rust-hex-conservative-0.2.2
    rust-hex-lit-0.1.1
    rust-home-0.5.12
    rust-http-0.2.12
    rust-http-1.4.0
    rust-http-body-0.4.6
    rust-http-body-1.0.1
    rust-http-body-util-0.1.3
    rust-httparse-1.10.1
    rust-httpdate-1.0.3
    rust-hyper-0.14.32
    rust-hyper-1.8.1
    rust-hyper-timeout-0.4.1
    rust-hyper-util-0.1.20
    rust-iana-time-zone-0.1.65
    rust-iana-time-zone-haiku-0.1.2
    rust-icu-collections-2.1.1
    rust-icu-locale-core-2.1.1
    rust-icu-normalizer-2.1.1
    rust-icu-normalizer-data-2.1.1
    rust-icu-properties-2.1.2
    rust-icu-properties-data-2.1.2
    rust-icu-provider-2.1.1
    rust-id-arena-2.3.0
    rust-idna-0.2.3
    rust-idna-1.1.0
    rust-idna-adapter-1.2.1
    rust-indexmap-1.9.3
    rust-indexmap-2.13.0
    rust-ipnet-2.11.0
    rust-is-terminal-0.4.17
    rust-itertools-0.10.5
    rust-itertools-0.13.0
    rust-itertools-0.14.0
    rust-itoa-1.0.17
    rust-jobserver-0.1.34
    rust-js-sys-0.3.91
    rust-jsonrpc-0.12.0.aaa0af3
    rust-jsonrpc-0.18.0
    rust-jwalk-0.8.1
    rust-kernel32-sys-0.2.2
    rust-lazy-static-1.5.0
    rust-leb128fmt-0.1.0
    rust-libc-0.2.185
    rust-libloading-0.8.9
    rust-libredox-0.1.14
    rust-librocksdb-sys-0.17.3+10.4.2-unbundled
    rust-libz-sys-1.1.24-unbundled
    rust-linux-raw-sys-0.4.15
    rust-linux-raw-sys-0.12.1
    rust-litemap-0.8.1
    rust-litrs-1.0.0
    rust-lock-api-0.4.14
    rust-log-0.4.29
    rust-lz4-sys-1.11.1+lz4-1.10.0-unbundled
    rust-matchers-0.2.0
    rust-matches-0.1.10
    rust-matchit-0.7.3
    rust-memchr-2.8.0
    rust-mime-0.3.17
    rust-minimal-lexical-0.2.1
    rust-miniz-oxide-0.8.9
    rust-minreq-2.14.1
    rust-mio-1.2.0
    rust-nom-7.1.3
    rust-num-conv-0.2.0
    rust-num-traits-0.2.19
    rust-num-cpus-1.17.0
    rust-object-0.37.3
    rust-once-cell-1.21.3
    rust-oorandom-11.1.5
    rust-opentelemetry-0.20.0
    rust-opentelemetry-http-0.9.0
    rust-opentelemetry-otlp-0.13.0
    rust-opentelemetry-proto-0.3.0
    rust-opentelemetry-semantic-conventions-0.12.0
    rust-opentelemetry-api-0.20.0
    rust-opentelemetry-sdk-0.20.0
    rust-option-ext-0.2.0
    rust-ordered-float-3.9.2
    rust-page-size-0.6.0
    rust-parking-lot-0.12.5
    rust-parking-lot-core-0.9.12
    rust-percent-encoding-2.3.2
    rust-pin-project-1.1.11
    rust-pin-project-internal-1.1.11
    rust-pin-project-lite-0.2.17
    rust-pin-utils-0.1.0
    rust-pkg-config-0.3.32
    rust-plain-0.2.3
    rust-plotters-0.3.7
    rust-plotters-backend-0.3.7
    rust-plotters-svg-0.3.7
    rust-potential-utf-0.1.4
    rust-powerfmt-0.2.0
    rust-ppv-lite86-0.2.21
    rust-prettyplease-0.2.37
    rust-proc-macro-hack-0.5.20+deprecated
    rust-proc-macro2-1.0.106
    rust-prometheus-0.14.0
    rust-prost-0.11.9
    rust-prost-derive-0.11.9
    rust-protobuf-3.7.2
    rust-protobuf-support-3.7.2
    rust-publicsuffix-1.5.6
    rust-qstring-0.7.2
    rust-quote-1.0.44
    rust-r-efi-5.3.0
    rust-rand-0.8.5
    rust-rand-0.9.2
    rust-rand-chacha-0.3.1
    rust-rand-chacha-0.9.0
    rust-rand-core-0.6.4
    rust-rand-core-0.9.5
    rust-rayon-1.11.0
    rust-rayon-core-1.13.0
    rust-redox-syscall-0.5.18
    rust-redox-syscall-0.7.3
    rust-redox-users-0.5.2
    rust-regex-1.12.3
    rust-regex-automata-0.4.14
    rust-regex-syntax-0.8.10
    rust-reqwest-0.11.27
    rust-ring-0.16.20
    rust-ring-0.17.14
    rust-rocksdb-0.24.0
    rust-rustc-demangle-0.1.27
    rust-rustc-hash-2.1.1
    rust-rustc-version-0.2.3
    rust-rustix-0.38.44
    rust-rustix-1.1.4
    rust-rustls-0.16.0
    rust-rustls-0.19.1
    rust-rustls-0.21.12
    rust-rustls-webpki-0.101.7
    rust-rustversion-1.0.22
    rust-ryu-1.0.23
    rust-same-file-1.0.6
    rust-scopeguard-1.2.0
    rust-sct-0.6.1
    rust-sct-0.7.1
    rust-secp256k1-0.20.3
    rust-secp256k1-0.29.1
    rust-secp256k1-sys-0.4.2-unbundled
    rust-secp256k1-sys-0.10.1-unbundled
    rust-secp256k1-zkp-0.11.0
    rust-secp256k1-zkp-sys-0.10.1
    rust-semver-0.9.0
    rust-semver-1.0.27
    rust-semver-parser-0.7.0
    rust-serde-1.0.228
    rust-serde-core-1.0.228
    rust-serde-derive-1.0.228
    rust-serde-json-1.0.149
    rust-serde-spanned-0.6.9
    rust-serde-urlencoded-0.7.1
    rust-sha1-0.6.1
    rust-sha1-smol-1.0.1
    rust-sharded-slab-0.1.7
    rust-shlex-1.3.0
    rust-signal-hook-0.4.3
    rust-signal-hook-registry-1.4.8
    rust-simd-adler32-0.3.8
    rust-slab-0.4.12
    rust-smallvec-1.15.1
    rust-socket2-0.5.10
    rust-socket2-0.6.3
    rust-socks-0.3.4
    rust-spin-0.5.2
    rust-stable-deref-trait-1.2.1
    rust-standback-0.2.17
    rust-stderrlog-0.6.0
    rust-stdweb-0.4.20
    rust-stdweb-derive-0.5.3
    rust-stdweb-internal-macros-0.2.9
    rust-stdweb-internal-runtime-0.1.5
    rust-strsim-0.8.0
    rust-syn-1.0.109
    rust-syn-2.0.117
    rust-sync-wrapper-0.1.2
    rust-synstructure-0.13.2
    rust-sysconf-0.3.4
    rust-system-configuration-0.5.1
    rust-system-configuration-sys-0.5.0
    rust-system-deps-6.2.2
    rust-tar-0.4.45
    rust-target-lexicon-0.12.16
    rust-tempfile-3.26.0
    rust-termcolor-1.1.3
    rust-textwrap-0.11.0
    rust-thiserror-1.0.69
    rust-thiserror-2.0.18
    rust-thiserror-impl-1.0.69
    rust-thiserror-impl-2.0.18
    rust-thread-local-1.1.9
    rust-tikv-jemalloc-sys-0.6.1+5.3.0-1-ge13ca993e8ccb9ba9847cc330696e02839f328f7-unbundled
    rust-tikv-jemallocator-0.6.1
    rust-time-0.2.27
    rust-time-0.3.47
    rust-time-core-0.1.8
    rust-time-macros-0.1.1
    rust-time-macros-0.2.27
    rust-time-macros-impl-0.1.2
    rust-tiny-http-0.12.0
    rust-tinystr-0.8.2
    rust-tinytemplate-1.2.1
    rust-tinyvec-1.10.0
    rust-tinyvec-macros-0.1.1
    rust-tokio-1.52.0
    rust-tokio-io-timeout-1.2.1
    rust-tokio-macros-2.7.0
    rust-tokio-stream-0.1.18
    rust-tokio-util-0.7.18
    rust-toml-0.8.23
    rust-toml-datetime-0.6.11
    rust-toml-edit-0.22.27
    rust-tonic-0.9.2
    rust-tower-0.4.13
    rust-tower-layer-0.3.3
    rust-tower-service-0.3.3
    rust-tracing-0.1.44
    rust-tracing-attributes-0.1.31
    rust-tracing-core-0.1.36
    rust-tracing-log-0.1.4
    rust-tracing-opentelemetry-0.21.0
    rust-tracing-subscriber-0.3.22
    rust-try-lock-0.2.5
    rust-unicode-bidi-0.3.18
    rust-unicode-ident-1.0.24
    rust-unicode-normalization-0.1.25
    rust-unicode-width-0.1.14
    rust-unicode-xid-0.2.6
    rust-untrusted-0.7.1
    rust-untrusted-0.9.0
    rust-ureq-1.5.5
    rust-ureq-3.2.0
    rust-ureq-proto-0.5.3
    rust-url-2.5.8
    rust-urlencoding-2.1.3
    rust-utf-8-0.7.6
    rust-utf8-iter-1.0.4
    rust-valuable-0.1.1
    rust-vcpkg-0.2.15
    rust-vec-map-0.8.2
    rust-version-compare-0.2.1
    rust-version-check-0.9.5
    rust-walkdir-2.5.0
    rust-want-0.3.1
    rust-wasi-0.11.1+wasi-snapshot-preview1
    rust-wasip2-1.0.2+wasi-0.2.9
    rust-wasip3-0.4.0+wasi-0.3.0-rc-2026-01-06
    rust-wasm-bindgen-0.2.114
    rust-wasm-bindgen-futures-0.4.64
    rust-wasm-bindgen-macro-0.2.114
    rust-wasm-bindgen-macro-support-0.2.114
    rust-wasm-bindgen-shared-0.2.114
    rust-wasm-encoder-0.244.0
    rust-wasm-metadata-0.244.0
    rust-wasmparser-0.244.0
    rust-web-sys-0.3.91
    rust-webpki-0.21.4
    rust-webpki-roots-0.19.0
    rust-webpki-roots-0.21.1
    rust-webpki-roots-0.25.4
    rust-which-3.1.1
    rust-which-4.4.2
    rust-winapi-0.2.8
    rust-winapi-0.3.9
    rust-winapi-build-0.1.1
    rust-winapi-i686-pc-windows-gnu-0.4.0
    rust-winapi-util-0.1.11
    rust-winapi-x86-64-pc-windows-gnu-0.4.0
    rust-windows-core-0.62.2
    rust-windows-implement-0.60.2
    rust-windows-interface-0.59.3
    rust-windows-link-0.2.1
    rust-windows-result-0.4.1
    rust-windows-strings-0.5.1
    rust-windows-sys-0.48.0
    rust-windows-sys-0.52.0
    rust-windows-sys-0.59.0
    rust-windows-sys-0.61.2
    rust-windows-targets-0.48.5
    rust-windows-targets-0.52.6
    rust-windows-aarch64-gnullvm-0.48.5
    rust-windows-aarch64-gnullvm-0.52.6
    rust-windows-aarch64-msvc-0.48.5
    rust-windows-aarch64-msvc-0.52.6
    rust-windows-i686-gnu-0.48.5
    rust-windows-i686-gnu-0.52.6
    rust-windows-i686-gnullvm-0.52.6
    rust-windows-i686-msvc-0.48.5
    rust-windows-i686-msvc-0.52.6
    rust-windows-x86-64-gnu-0.48.5
    rust-windows-x86-64-gnu-0.52.6
    rust-windows-x86-64-gnullvm-0.48.5
    rust-windows-x86-64-gnullvm-0.52.6
    rust-windows-x86-64-msvc-0.48.5
    rust-windows-x86-64-msvc-0.52.6
    rust-winnow-0.7.14
    rust-winreg-0.50.0
    rust-wit-bindgen-0.51.0
    rust-wit-bindgen-core-0.51.0
    rust-wit-bindgen-rust-0.51.0
    rust-wit-bindgen-rust-macro-0.51.0
    rust-wit-component-0.244.0
    rust-wit-parser-0.244.0
    rust-writeable-0.6.2
    rust-xattr-1.6.1
    rust-yoke-0.8.1
    rust-yoke-derive-0.8.1
    rust-zerocopy-0.8.40
    rust-zerocopy-derive-0.8.40
    rust-zerofrom-0.1.6
    rust-zerofrom-derive-0.1.6
    rust-zeromq-src-0.2.6+4.3.4-unbundled
    rust-zerotrie-0.2.3
    rust-zerovec-0.11.5
    rust-zerovec-derive-0.11.2
    rust-zip-0.6.6
    rust-zmij-1.0.21
    rust-zmq-0.10.0
    rust-zmq-sys-0.12.0-unbundled
    rust-zstd-sys-2.0.16+zstd.1.5.7-unbundled)))
