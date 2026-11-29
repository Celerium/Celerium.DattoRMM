function Set-DattoRMMDeviceUDF {
<#
    .SYNOPSIS
        Sets the user defined fields of a device identified by the given device Uid

    .DESCRIPTION
        The Set-DattoRMMDeviceUDF cmdlet invokes the POST method of the /v2/device/{deviceUid}/udf endpoint (Sets the user defined fields of a device identified by the given device Uid)

        All UDF values are accepted as strings. Any user defined field supplied with an empty or null value will be deleted. All user defined fields not supplied will retain their current values. The API attempts to parse string values into their configured types (BOOLEAN/NUMBER/DATE). If a value cannot be parsed to match its configured type, it will be stored as a string and flagged as a type mismatch.

        Every user defined field has its own parameter (-Udf1, -Udf2, etc.) in the 'Fields' parameter set, or the fields are sent as a whole with the -Data parameter (or from the pipeline) in the 'Data' parameter set, such as -Data @{ udf1 = 'Value' }. A field with an empty value is cleared & fields that are not sent keep their current value. At least one field must be defined

        This is a write function. It changes data in Datto RMM. Use -WhatIf to see the request without sending it

    .PARAMETER DeviceUid
        The UID of the device

    .PARAMETER Udf1
        The value of user defined field 1, an empty value clears the field

    .PARAMETER Udf2
        The value of user defined field 2, an empty value clears the field

    .PARAMETER Udf3
        The value of user defined field 3, an empty value clears the field

    .PARAMETER Udf4
        The value of user defined field 4, an empty value clears the field

    .PARAMETER Udf5
        The value of user defined field 5, an empty value clears the field

    .PARAMETER Udf6
        The value of user defined field 6, an empty value clears the field

    .PARAMETER Udf7
        The value of user defined field 7, an empty value clears the field

    .PARAMETER Udf8
        The value of user defined field 8, an empty value clears the field

    .PARAMETER Udf9
        The value of user defined field 9, an empty value clears the field

    .PARAMETER Udf10
        The value of user defined field 10, an empty value clears the field

    .PARAMETER Udf11
        The value of user defined field 11, an empty value clears the field

    .PARAMETER Udf12
        The value of user defined field 12, an empty value clears the field

    .PARAMETER Udf13
        The value of user defined field 13, an empty value clears the field

    .PARAMETER Udf14
        The value of user defined field 14, an empty value clears the field

    .PARAMETER Udf15
        The value of user defined field 15, an empty value clears the field

    .PARAMETER Udf16
        The value of user defined field 16, an empty value clears the field

    .PARAMETER Udf17
        The value of user defined field 17, an empty value clears the field

    .PARAMETER Udf18
        The value of user defined field 18, an empty value clears the field

    .PARAMETER Udf19
        The value of user defined field 19, an empty value clears the field

    .PARAMETER Udf20
        The value of user defined field 20, an empty value clears the field

    .PARAMETER Udf21
        The value of user defined field 21, an empty value clears the field

    .PARAMETER Udf22
        The value of user defined field 22, an empty value clears the field

    .PARAMETER Udf23
        The value of user defined field 23, an empty value clears the field

    .PARAMETER Udf24
        The value of user defined field 24, an empty value clears the field

    .PARAMETER Udf25
        The value of user defined field 25, an empty value clears the field

    .PARAMETER Udf26
        The value of user defined field 26, an empty value clears the field

    .PARAMETER Udf27
        The value of user defined field 27, an empty value clears the field

    .PARAMETER Udf28
        The value of user defined field 28, an empty value clears the field

    .PARAMETER Udf29
        The value of user defined field 29, an empty value clears the field

    .PARAMETER Udf30
        The value of user defined field 30, an empty value clears the field

    .PARAMETER Udf31
        The value of user defined field 31, an empty value clears the field

    .PARAMETER Udf32
        The value of user defined field 32, an empty value clears the field

    .PARAMETER Udf33
        The value of user defined field 33, an empty value clears the field

    .PARAMETER Udf34
        The value of user defined field 34, an empty value clears the field

    .PARAMETER Udf35
        The value of user defined field 35, an empty value clears the field

    .PARAMETER Udf36
        The value of user defined field 36, an empty value clears the field

    .PARAMETER Udf37
        The value of user defined field 37, an empty value clears the field

    .PARAMETER Udf38
        The value of user defined field 38, an empty value clears the field

    .PARAMETER Udf39
        The value of user defined field 39, an empty value clears the field

    .PARAMETER Udf40
        The value of user defined field 40, an empty value clears the field

    .PARAMETER Udf41
        The value of user defined field 41, an empty value clears the field

    .PARAMETER Udf42
        The value of user defined field 42, an empty value clears the field

    .PARAMETER Udf43
        The value of user defined field 43, an empty value clears the field

    .PARAMETER Udf44
        The value of user defined field 44, an empty value clears the field

    .PARAMETER Udf45
        The value of user defined field 45, an empty value clears the field

    .PARAMETER Udf46
        The value of user defined field 46, an empty value clears the field

    .PARAMETER Udf47
        The value of user defined field 47, an empty value clears the field

    .PARAMETER Udf48
        The value of user defined field 48, an empty value clears the field

    .PARAMETER Udf49
        The value of user defined field 49, an empty value clears the field

    .PARAMETER Udf50
        The value of user defined field 50, an empty value clears the field

    .PARAMETER Udf51
        The value of user defined field 51, an empty value clears the field

    .PARAMETER Udf52
        The value of user defined field 52, an empty value clears the field

    .PARAMETER Udf53
        The value of user defined field 53, an empty value clears the field

    .PARAMETER Udf54
        The value of user defined field 54, an empty value clears the field

    .PARAMETER Udf55
        The value of user defined field 55, an empty value clears the field

    .PARAMETER Udf56
        The value of user defined field 56, an empty value clears the field

    .PARAMETER Udf57
        The value of user defined field 57, an empty value clears the field

    .PARAMETER Udf58
        The value of user defined field 58, an empty value clears the field

    .PARAMETER Udf59
        The value of user defined field 59, an empty value clears the field

    .PARAMETER Udf60
        The value of user defined field 60, an empty value clears the field

    .PARAMETER Udf61
        The value of user defined field 61, an empty value clears the field

    .PARAMETER Udf62
        The value of user defined field 62, an empty value clears the field

    .PARAMETER Udf63
        The value of user defined field 63, an empty value clears the field

    .PARAMETER Udf64
        The value of user defined field 64, an empty value clears the field

    .PARAMETER Udf65
        The value of user defined field 65, an empty value clears the field

    .PARAMETER Udf66
        The value of user defined field 66, an empty value clears the field

    .PARAMETER Udf67
        The value of user defined field 67, an empty value clears the field

    .PARAMETER Udf68
        The value of user defined field 68, an empty value clears the field

    .PARAMETER Udf69
        The value of user defined field 69, an empty value clears the field

    .PARAMETER Udf70
        The value of user defined field 70, an empty value clears the field

    .PARAMETER Udf71
        The value of user defined field 71, an empty value clears the field

    .PARAMETER Udf72
        The value of user defined field 72, an empty value clears the field

    .PARAMETER Udf73
        The value of user defined field 73, an empty value clears the field

    .PARAMETER Udf74
        The value of user defined field 74, an empty value clears the field

    .PARAMETER Udf75
        The value of user defined field 75, an empty value clears the field

    .PARAMETER Udf76
        The value of user defined field 76, an empty value clears the field

    .PARAMETER Udf77
        The value of user defined field 77, an empty value clears the field

    .PARAMETER Udf78
        The value of user defined field 78, an empty value clears the field

    .PARAMETER Udf79
        The value of user defined field 79, an empty value clears the field

    .PARAMETER Udf80
        The value of user defined field 80, an empty value clears the field

    .PARAMETER Udf81
        The value of user defined field 81, an empty value clears the field

    .PARAMETER Udf82
        The value of user defined field 82, an empty value clears the field

    .PARAMETER Udf83
        The value of user defined field 83, an empty value clears the field

    .PARAMETER Udf84
        The value of user defined field 84, an empty value clears the field

    .PARAMETER Udf85
        The value of user defined field 85, an empty value clears the field

    .PARAMETER Udf86
        The value of user defined field 86, an empty value clears the field

    .PARAMETER Udf87
        The value of user defined field 87, an empty value clears the field

    .PARAMETER Udf88
        The value of user defined field 88, an empty value clears the field

    .PARAMETER Udf89
        The value of user defined field 89, an empty value clears the field

    .PARAMETER Udf90
        The value of user defined field 90, an empty value clears the field

    .PARAMETER Udf91
        The value of user defined field 91, an empty value clears the field

    .PARAMETER Udf92
        The value of user defined field 92, an empty value clears the field

    .PARAMETER Udf93
        The value of user defined field 93, an empty value clears the field

    .PARAMETER Udf94
        The value of user defined field 94, an empty value clears the field

    .PARAMETER Udf95
        The value of user defined field 95, an empty value clears the field

    .PARAMETER Udf96
        The value of user defined field 96, an empty value clears the field

    .PARAMETER Udf97
        The value of user defined field 97, an empty value clears the field

    .PARAMETER Udf98
        The value of user defined field 98, an empty value clears the field

    .PARAMETER Udf99
        The value of user defined field 99, an empty value clears the field

    .PARAMETER Udf100
        The value of user defined field 100, an empty value clears the field

    .PARAMETER Udf101
        The value of user defined field 101, an empty value clears the field

    .PARAMETER Udf102
        The value of user defined field 102, an empty value clears the field

    .PARAMETER Udf103
        The value of user defined field 103, an empty value clears the field

    .PARAMETER Udf104
        The value of user defined field 104, an empty value clears the field

    .PARAMETER Udf105
        The value of user defined field 105, an empty value clears the field

    .PARAMETER Udf106
        The value of user defined field 106, an empty value clears the field

    .PARAMETER Udf107
        The value of user defined field 107, an empty value clears the field

    .PARAMETER Udf108
        The value of user defined field 108, an empty value clears the field

    .PARAMETER Udf109
        The value of user defined field 109, an empty value clears the field

    .PARAMETER Udf110
        The value of user defined field 110, an empty value clears the field

    .PARAMETER Udf111
        The value of user defined field 111, an empty value clears the field

    .PARAMETER Udf112
        The value of user defined field 112, an empty value clears the field

    .PARAMETER Udf113
        The value of user defined field 113, an empty value clears the field

    .PARAMETER Udf114
        The value of user defined field 114, an empty value clears the field

    .PARAMETER Udf115
        The value of user defined field 115, an empty value clears the field

    .PARAMETER Udf116
        The value of user defined field 116, an empty value clears the field

    .PARAMETER Udf117
        The value of user defined field 117, an empty value clears the field

    .PARAMETER Udf118
        The value of user defined field 118, an empty value clears the field

    .PARAMETER Udf119
        The value of user defined field 119, an empty value clears the field

    .PARAMETER Udf120
        The value of user defined field 120, an empty value clears the field

    .PARAMETER Udf121
        The value of user defined field 121, an empty value clears the field

    .PARAMETER Udf122
        The value of user defined field 122, an empty value clears the field

    .PARAMETER Udf123
        The value of user defined field 123, an empty value clears the field

    .PARAMETER Udf124
        The value of user defined field 124, an empty value clears the field

    .PARAMETER Udf125
        The value of user defined field 125, an empty value clears the field

    .PARAMETER Udf126
        The value of user defined field 126, an empty value clears the field

    .PARAMETER Udf127
        The value of user defined field 127, an empty value clears the field

    .PARAMETER Udf128
        The value of user defined field 128, an empty value clears the field

    .PARAMETER Udf129
        The value of user defined field 129, an empty value clears the field

    .PARAMETER Udf130
        The value of user defined field 130, an empty value clears the field

    .PARAMETER Udf131
        The value of user defined field 131, an empty value clears the field

    .PARAMETER Udf132
        The value of user defined field 132, an empty value clears the field

    .PARAMETER Udf133
        The value of user defined field 133, an empty value clears the field

    .PARAMETER Udf134
        The value of user defined field 134, an empty value clears the field

    .PARAMETER Udf135
        The value of user defined field 135, an empty value clears the field

    .PARAMETER Udf136
        The value of user defined field 136, an empty value clears the field

    .PARAMETER Udf137
        The value of user defined field 137, an empty value clears the field

    .PARAMETER Udf138
        The value of user defined field 138, an empty value clears the field

    .PARAMETER Udf139
        The value of user defined field 139, an empty value clears the field

    .PARAMETER Udf140
        The value of user defined field 140, an empty value clears the field

    .PARAMETER Udf141
        The value of user defined field 141, an empty value clears the field

    .PARAMETER Udf142
        The value of user defined field 142, an empty value clears the field

    .PARAMETER Udf143
        The value of user defined field 143, an empty value clears the field

    .PARAMETER Udf144
        The value of user defined field 144, an empty value clears the field

    .PARAMETER Udf145
        The value of user defined field 145, an empty value clears the field

    .PARAMETER Udf146
        The value of user defined field 146, an empty value clears the field

    .PARAMETER Udf147
        The value of user defined field 147, an empty value clears the field

    .PARAMETER Udf148
        The value of user defined field 148, an empty value clears the field

    .PARAMETER Udf149
        The value of user defined field 149, an empty value clears the field

    .PARAMETER Udf150
        The value of user defined field 150, an empty value clears the field

    .PARAMETER Udf151
        The value of user defined field 151, an empty value clears the field

    .PARAMETER Udf152
        The value of user defined field 152, an empty value clears the field

    .PARAMETER Udf153
        The value of user defined field 153, an empty value clears the field

    .PARAMETER Udf154
        The value of user defined field 154, an empty value clears the field

    .PARAMETER Udf155
        The value of user defined field 155, an empty value clears the field

    .PARAMETER Udf156
        The value of user defined field 156, an empty value clears the field

    .PARAMETER Udf157
        The value of user defined field 157, an empty value clears the field

    .PARAMETER Udf158
        The value of user defined field 158, an empty value clears the field

    .PARAMETER Udf159
        The value of user defined field 159, an empty value clears the field

    .PARAMETER Udf160
        The value of user defined field 160, an empty value clears the field

    .PARAMETER Udf161
        The value of user defined field 161, an empty value clears the field

    .PARAMETER Udf162
        The value of user defined field 162, an empty value clears the field

    .PARAMETER Udf163
        The value of user defined field 163, an empty value clears the field

    .PARAMETER Udf164
        The value of user defined field 164, an empty value clears the field

    .PARAMETER Udf165
        The value of user defined field 165, an empty value clears the field

    .PARAMETER Udf166
        The value of user defined field 166, an empty value clears the field

    .PARAMETER Udf167
        The value of user defined field 167, an empty value clears the field

    .PARAMETER Udf168
        The value of user defined field 168, an empty value clears the field

    .PARAMETER Udf169
        The value of user defined field 169, an empty value clears the field

    .PARAMETER Udf170
        The value of user defined field 170, an empty value clears the field

    .PARAMETER Udf171
        The value of user defined field 171, an empty value clears the field

    .PARAMETER Udf172
        The value of user defined field 172, an empty value clears the field

    .PARAMETER Udf173
        The value of user defined field 173, an empty value clears the field

    .PARAMETER Udf174
        The value of user defined field 174, an empty value clears the field

    .PARAMETER Udf175
        The value of user defined field 175, an empty value clears the field

    .PARAMETER Udf176
        The value of user defined field 176, an empty value clears the field

    .PARAMETER Udf177
        The value of user defined field 177, an empty value clears the field

    .PARAMETER Udf178
        The value of user defined field 178, an empty value clears the field

    .PARAMETER Udf179
        The value of user defined field 179, an empty value clears the field

    .PARAMETER Udf180
        The value of user defined field 180, an empty value clears the field

    .PARAMETER Udf181
        The value of user defined field 181, an empty value clears the field

    .PARAMETER Udf182
        The value of user defined field 182, an empty value clears the field

    .PARAMETER Udf183
        The value of user defined field 183, an empty value clears the field

    .PARAMETER Udf184
        The value of user defined field 184, an empty value clears the field

    .PARAMETER Udf185
        The value of user defined field 185, an empty value clears the field

    .PARAMETER Udf186
        The value of user defined field 186, an empty value clears the field

    .PARAMETER Udf187
        The value of user defined field 187, an empty value clears the field

    .PARAMETER Udf188
        The value of user defined field 188, an empty value clears the field

    .PARAMETER Udf189
        The value of user defined field 189, an empty value clears the field

    .PARAMETER Udf190
        The value of user defined field 190, an empty value clears the field

    .PARAMETER Udf191
        The value of user defined field 191, an empty value clears the field

    .PARAMETER Udf192
        The value of user defined field 192, an empty value clears the field

    .PARAMETER Udf193
        The value of user defined field 193, an empty value clears the field

    .PARAMETER Udf194
        The value of user defined field 194, an empty value clears the field

    .PARAMETER Udf195
        The value of user defined field 195, an empty value clears the field

    .PARAMETER Udf196
        The value of user defined field 196, an empty value clears the field

    .PARAMETER Udf197
        The value of user defined field 197, an empty value clears the field

    .PARAMETER Udf198
        The value of user defined field 198, an empty value clears the field

    .PARAMETER Udf199
        The value of user defined field 199, an empty value clears the field

    .PARAMETER Udf200
        The value of user defined field 200, an empty value clears the field

    .PARAMETER Udf201
        The value of user defined field 201, an empty value clears the field

    .PARAMETER Udf202
        The value of user defined field 202, an empty value clears the field

    .PARAMETER Udf203
        The value of user defined field 203, an empty value clears the field

    .PARAMETER Udf204
        The value of user defined field 204, an empty value clears the field

    .PARAMETER Udf205
        The value of user defined field 205, an empty value clears the field

    .PARAMETER Udf206
        The value of user defined field 206, an empty value clears the field

    .PARAMETER Udf207
        The value of user defined field 207, an empty value clears the field

    .PARAMETER Udf208
        The value of user defined field 208, an empty value clears the field

    .PARAMETER Udf209
        The value of user defined field 209, an empty value clears the field

    .PARAMETER Udf210
        The value of user defined field 210, an empty value clears the field

    .PARAMETER Udf211
        The value of user defined field 211, an empty value clears the field

    .PARAMETER Udf212
        The value of user defined field 212, an empty value clears the field

    .PARAMETER Udf213
        The value of user defined field 213, an empty value clears the field

    .PARAMETER Udf214
        The value of user defined field 214, an empty value clears the field

    .PARAMETER Udf215
        The value of user defined field 215, an empty value clears the field

    .PARAMETER Udf216
        The value of user defined field 216, an empty value clears the field

    .PARAMETER Udf217
        The value of user defined field 217, an empty value clears the field

    .PARAMETER Udf218
        The value of user defined field 218, an empty value clears the field

    .PARAMETER Udf219
        The value of user defined field 219, an empty value clears the field

    .PARAMETER Udf220
        The value of user defined field 220, an empty value clears the field

    .PARAMETER Udf221
        The value of user defined field 221, an empty value clears the field

    .PARAMETER Udf222
        The value of user defined field 222, an empty value clears the field

    .PARAMETER Udf223
        The value of user defined field 223, an empty value clears the field

    .PARAMETER Udf224
        The value of user defined field 224, an empty value clears the field

    .PARAMETER Udf225
        The value of user defined field 225, an empty value clears the field

    .PARAMETER Udf226
        The value of user defined field 226, an empty value clears the field

    .PARAMETER Udf227
        The value of user defined field 227, an empty value clears the field

    .PARAMETER Udf228
        The value of user defined field 228, an empty value clears the field

    .PARAMETER Udf229
        The value of user defined field 229, an empty value clears the field

    .PARAMETER Udf230
        The value of user defined field 230, an empty value clears the field

    .PARAMETER Udf231
        The value of user defined field 231, an empty value clears the field

    .PARAMETER Udf232
        The value of user defined field 232, an empty value clears the field

    .PARAMETER Udf233
        The value of user defined field 233, an empty value clears the field

    .PARAMETER Udf234
        The value of user defined field 234, an empty value clears the field

    .PARAMETER Udf235
        The value of user defined field 235, an empty value clears the field

    .PARAMETER Udf236
        The value of user defined field 236, an empty value clears the field

    .PARAMETER Udf237
        The value of user defined field 237, an empty value clears the field

    .PARAMETER Udf238
        The value of user defined field 238, an empty value clears the field

    .PARAMETER Udf239
        The value of user defined field 239, an empty value clears the field

    .PARAMETER Udf240
        The value of user defined field 240, an empty value clears the field

    .PARAMETER Udf241
        The value of user defined field 241, an empty value clears the field

    .PARAMETER Udf242
        The value of user defined field 242, an empty value clears the field

    .PARAMETER Udf243
        The value of user defined field 243, an empty value clears the field

    .PARAMETER Udf244
        The value of user defined field 244, an empty value clears the field

    .PARAMETER Udf245
        The value of user defined field 245, an empty value clears the field

    .PARAMETER Udf246
        The value of user defined field 246, an empty value clears the field

    .PARAMETER Udf247
        The value of user defined field 247, an empty value clears the field

    .PARAMETER Udf248
        The value of user defined field 248, an empty value clears the field

    .PARAMETER Udf249
        The value of user defined field 249, an empty value clears the field

    .PARAMETER Udf250
        The value of user defined field 250, an empty value clears the field

    .PARAMETER Udf251
        The value of user defined field 251, an empty value clears the field

    .PARAMETER Udf252
        The value of user defined field 252, an empty value clears the field

    .PARAMETER Udf253
        The value of user defined field 253, an empty value clears the field

    .PARAMETER Udf254
        The value of user defined field 254, an empty value clears the field

    .PARAMETER Udf255
        The value of user defined field 255, an empty value clears the field

    .PARAMETER Udf256
        The value of user defined field 256, an empty value clears the field

    .PARAMETER Udf257
        The value of user defined field 257, an empty value clears the field

    .PARAMETER Udf258
        The value of user defined field 258, an empty value clears the field

    .PARAMETER Udf259
        The value of user defined field 259, an empty value clears the field

    .PARAMETER Udf260
        The value of user defined field 260, an empty value clears the field

    .PARAMETER Udf261
        The value of user defined field 261, an empty value clears the field

    .PARAMETER Udf262
        The value of user defined field 262, an empty value clears the field

    .PARAMETER Udf263
        The value of user defined field 263, an empty value clears the field

    .PARAMETER Udf264
        The value of user defined field 264, an empty value clears the field

    .PARAMETER Udf265
        The value of user defined field 265, an empty value clears the field

    .PARAMETER Udf266
        The value of user defined field 266, an empty value clears the field

    .PARAMETER Udf267
        The value of user defined field 267, an empty value clears the field

    .PARAMETER Udf268
        The value of user defined field 268, an empty value clears the field

    .PARAMETER Udf269
        The value of user defined field 269, an empty value clears the field

    .PARAMETER Udf270
        The value of user defined field 270, an empty value clears the field

    .PARAMETER Udf271
        The value of user defined field 271, an empty value clears the field

    .PARAMETER Udf272
        The value of user defined field 272, an empty value clears the field

    .PARAMETER Udf273
        The value of user defined field 273, an empty value clears the field

    .PARAMETER Udf274
        The value of user defined field 274, an empty value clears the field

    .PARAMETER Udf275
        The value of user defined field 275, an empty value clears the field

    .PARAMETER Udf276
        The value of user defined field 276, an empty value clears the field

    .PARAMETER Udf277
        The value of user defined field 277, an empty value clears the field

    .PARAMETER Udf278
        The value of user defined field 278, an empty value clears the field

    .PARAMETER Udf279
        The value of user defined field 279, an empty value clears the field

    .PARAMETER Udf280
        The value of user defined field 280, an empty value clears the field

    .PARAMETER Udf281
        The value of user defined field 281, an empty value clears the field

    .PARAMETER Udf282
        The value of user defined field 282, an empty value clears the field

    .PARAMETER Udf283
        The value of user defined field 283, an empty value clears the field

    .PARAMETER Udf284
        The value of user defined field 284, an empty value clears the field

    .PARAMETER Udf285
        The value of user defined field 285, an empty value clears the field

    .PARAMETER Udf286
        The value of user defined field 286, an empty value clears the field

    .PARAMETER Udf287
        The value of user defined field 287, an empty value clears the field

    .PARAMETER Udf288
        The value of user defined field 288, an empty value clears the field

    .PARAMETER Udf289
        The value of user defined field 289, an empty value clears the field

    .PARAMETER Udf290
        The value of user defined field 290, an empty value clears the field

    .PARAMETER Udf291
        The value of user defined field 291, an empty value clears the field

    .PARAMETER Udf292
        The value of user defined field 292, an empty value clears the field

    .PARAMETER Udf293
        The value of user defined field 293, an empty value clears the field

    .PARAMETER Udf294
        The value of user defined field 294, an empty value clears the field

    .PARAMETER Udf295
        The value of user defined field 295, an empty value clears the field

    .PARAMETER Udf296
        The value of user defined field 296, an empty value clears the field

    .PARAMETER Udf297
        The value of user defined field 297, an empty value clears the field

    .PARAMETER Udf298
        The value of user defined field 298, an empty value clears the field

    .PARAMETER Udf299
        The value of user defined field 299, an empty value clears the field

    .PARAMETER Udf300
        The value of user defined field 300, an empty value clears the field

    .PARAMETER Data
        Defines the whole request body. Accepts a hashtable, an object, or a JSON string

        Used instead of the other body parameters

    .PARAMETER Raw
        Returns the full API response (pageDetails & data) instead of only the data

    .EXAMPLE
        Set-DattoRMMDeviceUDF -DeviceUid '00000000-0000-0000-0000-000000000000' -Udf1 'Example' -Udf2 '' -WhatIf

        Shows the POST request to the /v2/device/{deviceUid}/udf endpoint without sending it

    .EXAMPLE
        Set-DattoRMMDeviceUDF -DeviceUid '00000000-0000-0000-0000-000000000000' -Data @{ udf1 = 'Example' } -WhatIf

        Shows the POST request with the request body defined in the -Data parameter without sending it

    .NOTES
        Endpoint : POST /v2/device/{deviceUid}/udf

    .LINK
        https://celerium.github.io/Celerium.DattoRMM/site/Device/Set-DattoRMMDeviceUDF.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Fields', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Fields')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Data')]
        [Alias('Uid')]
        [ValidateNotNullOrEmpty()]
        [string]$DeviceUid,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf1,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf2,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf3,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf4,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf5,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf6,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf7,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf8,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf9,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf10,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf11,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf12,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf13,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf14,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf15,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf16,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf17,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf18,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf19,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf20,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf21,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf22,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf23,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf24,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf25,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf26,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf27,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf28,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf29,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf30,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf31,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf32,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf33,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf34,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf35,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf36,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf37,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf38,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf39,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf40,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf41,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf42,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf43,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf44,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf45,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf46,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf47,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf48,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf49,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf50,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf51,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf52,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf53,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf54,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf55,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf56,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf57,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf58,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf59,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf60,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf61,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf62,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf63,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf64,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf65,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf66,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf67,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf68,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf69,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf70,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf71,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf72,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf73,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf74,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf75,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf76,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf77,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf78,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf79,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf80,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf81,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf82,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf83,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf84,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf85,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf86,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf87,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf88,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf89,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf90,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf91,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf92,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf93,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf94,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf95,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf96,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf97,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf98,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf99,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf100,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf101,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf102,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf103,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf104,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf105,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf106,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf107,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf108,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf109,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf110,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf111,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf112,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf113,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf114,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf115,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf116,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf117,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf118,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf119,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf120,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf121,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf122,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf123,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf124,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf125,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf126,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf127,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf128,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf129,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf130,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf131,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf132,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf133,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf134,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf135,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf136,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf137,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf138,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf139,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf140,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf141,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf142,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf143,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf144,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf145,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf146,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf147,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf148,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf149,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf150,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf151,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf152,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf153,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf154,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf155,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf156,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf157,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf158,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf159,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf160,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf161,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf162,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf163,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf164,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf165,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf166,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf167,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf168,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf169,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf170,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf171,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf172,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf173,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf174,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf175,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf176,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf177,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf178,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf179,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf180,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf181,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf182,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf183,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf184,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf185,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf186,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf187,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf188,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf189,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf190,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf191,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf192,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf193,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf194,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf195,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf196,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf197,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf198,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf199,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf200,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf201,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf202,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf203,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf204,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf205,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf206,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf207,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf208,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf209,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf210,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf211,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf212,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf213,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf214,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf215,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf216,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf217,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf218,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf219,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf220,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf221,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf222,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf223,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf224,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf225,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf226,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf227,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf228,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf229,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf230,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf231,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf232,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf233,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf234,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf235,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf236,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf237,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf238,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf239,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf240,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf241,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf242,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf243,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf244,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf245,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf246,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf247,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf248,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf249,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf250,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf251,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf252,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf253,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf254,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf255,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf256,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf257,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf258,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf259,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf260,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf261,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf262,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf263,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf264,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf265,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf266,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf267,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf268,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf269,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf270,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf271,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf272,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf273,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf274,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf275,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf276,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf277,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf278,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf279,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf280,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf281,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf282,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf283,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf284,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf285,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf286,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf287,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf288,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf289,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf290,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf291,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf292,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf293,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf294,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf295,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf296,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf297,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf298,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf299,

        [Parameter(Mandatory = $false, ParameterSetName = 'Fields')]
        [string]$Udf300,

        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ParameterSetName = 'Data')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/v2/device/$([System.Uri]::EscapeDataString($DeviceUid))/udf"
        $UriParameters = Get-DattoRMMUriParameter -BoundParameter $PSBoundParameters -Exclude 'DeviceUid', 'Udf1', 'Udf2', 'Udf3', 'Udf4', 'Udf5', 'Udf6', 'Udf7', 'Udf8', 'Udf9', 'Udf10', 'Udf11', 'Udf12', 'Udf13', 'Udf14', 'Udf15', 'Udf16', 'Udf17', 'Udf18', 'Udf19', 'Udf20', 'Udf21', 'Udf22', 'Udf23', 'Udf24', 'Udf25', 'Udf26', 'Udf27', 'Udf28', 'Udf29', 'Udf30', 'Udf31', 'Udf32', 'Udf33', 'Udf34', 'Udf35', 'Udf36', 'Udf37', 'Udf38', 'Udf39', 'Udf40', 'Udf41', 'Udf42', 'Udf43', 'Udf44', 'Udf45', 'Udf46', 'Udf47', 'Udf48', 'Udf49', 'Udf50', 'Udf51', 'Udf52', 'Udf53', 'Udf54', 'Udf55', 'Udf56', 'Udf57', 'Udf58', 'Udf59', 'Udf60', 'Udf61', 'Udf62', 'Udf63', 'Udf64', 'Udf65', 'Udf66', 'Udf67', 'Udf68', 'Udf69', 'Udf70', 'Udf71', 'Udf72', 'Udf73', 'Udf74', 'Udf75', 'Udf76', 'Udf77', 'Udf78', 'Udf79', 'Udf80', 'Udf81', 'Udf82', 'Udf83', 'Udf84', 'Udf85', 'Udf86', 'Udf87', 'Udf88', 'Udf89', 'Udf90', 'Udf91', 'Udf92', 'Udf93', 'Udf94', 'Udf95', 'Udf96', 'Udf97', 'Udf98', 'Udf99', 'Udf100', 'Udf101', 'Udf102', 'Udf103', 'Udf104', 'Udf105', 'Udf106', 'Udf107', 'Udf108', 'Udf109', 'Udf110', 'Udf111', 'Udf112', 'Udf113', 'Udf114', 'Udf115', 'Udf116', 'Udf117', 'Udf118', 'Udf119', 'Udf120', 'Udf121', 'Udf122', 'Udf123', 'Udf124', 'Udf125', 'Udf126', 'Udf127', 'Udf128', 'Udf129', 'Udf130', 'Udf131', 'Udf132', 'Udf133', 'Udf134', 'Udf135', 'Udf136', 'Udf137', 'Udf138', 'Udf139', 'Udf140', 'Udf141', 'Udf142', 'Udf143', 'Udf144', 'Udf145', 'Udf146', 'Udf147', 'Udf148', 'Udf149', 'Udf150', 'Udf151', 'Udf152', 'Udf153', 'Udf154', 'Udf155', 'Udf156', 'Udf157', 'Udf158', 'Udf159', 'Udf160', 'Udf161', 'Udf162', 'Udf163', 'Udf164', 'Udf165', 'Udf166', 'Udf167', 'Udf168', 'Udf169', 'Udf170', 'Udf171', 'Udf172', 'Udf173', 'Udf174', 'Udf175', 'Udf176', 'Udf177', 'Udf178', 'Udf179', 'Udf180', 'Udf181', 'Udf182', 'Udf183', 'Udf184', 'Udf185', 'Udf186', 'Udf187', 'Udf188', 'Udf189', 'Udf190', 'Udf191', 'Udf192', 'Udf193', 'Udf194', 'Udf195', 'Udf196', 'Udf197', 'Udf198', 'Udf199', 'Udf200', 'Udf201', 'Udf202', 'Udf203', 'Udf204', 'Udf205', 'Udf206', 'Udf207', 'Udf208', 'Udf209', 'Udf210', 'Udf211', 'Udf212', 'Udf213', 'Udf214', 'Udf215', 'Udf216', 'Udf217', 'Udf218', 'Udf219', 'Udf220', 'Udf221', 'Udf222', 'Udf223', 'Udf224', 'Udf225', 'Udf226', 'Udf227', 'Udf228', 'Udf229', 'Udf230', 'Udf231', 'Udf232', 'Udf233', 'Udf234', 'Udf235', 'Udf236', 'Udf237', 'Udf238', 'Udf239', 'Udf240', 'Udf241', 'Udf242', 'Udf243', 'Udf244', 'Udf245', 'Udf246', 'Udf247', 'Udf248', 'Udf249', 'Udf250', 'Udf251', 'Udf252', 'Udf253', 'Udf254', 'Udf255', 'Udf256', 'Udf257', 'Udf258', 'Udf259', 'Udf260', 'Udf261', 'Udf262', 'Udf263', 'Udf264', 'Udf265', 'Udf266', 'Udf267', 'Udf268', 'Udf269', 'Udf270', 'Udf271', 'Udf272', 'Udf273', 'Udf274', 'Udf275', 'Udf276', 'Udf277', 'Udf278', 'Udf279', 'Udf280', 'Udf281', 'Udf282', 'Udf283', 'Udf284', 'Udf285', 'Udf286', 'Udf287', 'Udf288', 'Udf289', 'Udf290', 'Udf291', 'Udf292', 'Udf293', 'Udf294', 'Udf295', 'Udf296', 'Udf297', 'Udf298', 'Udf299', 'Udf300', 'Data'
        if ($PSCmdlet.ParameterSetName -eq 'Data') { $HasData = $true; $RequestData = $Data }
        else {
            if ($PSBoundParameters.ContainsKey('Udf1')) { $HasData = $true; $RequestData['udf1'] = $Udf1 }
            if ($PSBoundParameters.ContainsKey('Udf2')) { $HasData = $true; $RequestData['udf2'] = $Udf2 }
            if ($PSBoundParameters.ContainsKey('Udf3')) { $HasData = $true; $RequestData['udf3'] = $Udf3 }
            if ($PSBoundParameters.ContainsKey('Udf4')) { $HasData = $true; $RequestData['udf4'] = $Udf4 }
            if ($PSBoundParameters.ContainsKey('Udf5')) { $HasData = $true; $RequestData['udf5'] = $Udf5 }
            if ($PSBoundParameters.ContainsKey('Udf6')) { $HasData = $true; $RequestData['udf6'] = $Udf6 }
            if ($PSBoundParameters.ContainsKey('Udf7')) { $HasData = $true; $RequestData['udf7'] = $Udf7 }
            if ($PSBoundParameters.ContainsKey('Udf8')) { $HasData = $true; $RequestData['udf8'] = $Udf8 }
            if ($PSBoundParameters.ContainsKey('Udf9')) { $HasData = $true; $RequestData['udf9'] = $Udf9 }
            if ($PSBoundParameters.ContainsKey('Udf10')) { $HasData = $true; $RequestData['udf10'] = $Udf10 }
            if ($PSBoundParameters.ContainsKey('Udf11')) { $HasData = $true; $RequestData['udf11'] = $Udf11 }
            if ($PSBoundParameters.ContainsKey('Udf12')) { $HasData = $true; $RequestData['udf12'] = $Udf12 }
            if ($PSBoundParameters.ContainsKey('Udf13')) { $HasData = $true; $RequestData['udf13'] = $Udf13 }
            if ($PSBoundParameters.ContainsKey('Udf14')) { $HasData = $true; $RequestData['udf14'] = $Udf14 }
            if ($PSBoundParameters.ContainsKey('Udf15')) { $HasData = $true; $RequestData['udf15'] = $Udf15 }
            if ($PSBoundParameters.ContainsKey('Udf16')) { $HasData = $true; $RequestData['udf16'] = $Udf16 }
            if ($PSBoundParameters.ContainsKey('Udf17')) { $HasData = $true; $RequestData['udf17'] = $Udf17 }
            if ($PSBoundParameters.ContainsKey('Udf18')) { $HasData = $true; $RequestData['udf18'] = $Udf18 }
            if ($PSBoundParameters.ContainsKey('Udf19')) { $HasData = $true; $RequestData['udf19'] = $Udf19 }
            if ($PSBoundParameters.ContainsKey('Udf20')) { $HasData = $true; $RequestData['udf20'] = $Udf20 }
            if ($PSBoundParameters.ContainsKey('Udf21')) { $HasData = $true; $RequestData['udf21'] = $Udf21 }
            if ($PSBoundParameters.ContainsKey('Udf22')) { $HasData = $true; $RequestData['udf22'] = $Udf22 }
            if ($PSBoundParameters.ContainsKey('Udf23')) { $HasData = $true; $RequestData['udf23'] = $Udf23 }
            if ($PSBoundParameters.ContainsKey('Udf24')) { $HasData = $true; $RequestData['udf24'] = $Udf24 }
            if ($PSBoundParameters.ContainsKey('Udf25')) { $HasData = $true; $RequestData['udf25'] = $Udf25 }
            if ($PSBoundParameters.ContainsKey('Udf26')) { $HasData = $true; $RequestData['udf26'] = $Udf26 }
            if ($PSBoundParameters.ContainsKey('Udf27')) { $HasData = $true; $RequestData['udf27'] = $Udf27 }
            if ($PSBoundParameters.ContainsKey('Udf28')) { $HasData = $true; $RequestData['udf28'] = $Udf28 }
            if ($PSBoundParameters.ContainsKey('Udf29')) { $HasData = $true; $RequestData['udf29'] = $Udf29 }
            if ($PSBoundParameters.ContainsKey('Udf30')) { $HasData = $true; $RequestData['udf30'] = $Udf30 }
            if ($PSBoundParameters.ContainsKey('Udf31')) { $HasData = $true; $RequestData['udf31'] = $Udf31 }
            if ($PSBoundParameters.ContainsKey('Udf32')) { $HasData = $true; $RequestData['udf32'] = $Udf32 }
            if ($PSBoundParameters.ContainsKey('Udf33')) { $HasData = $true; $RequestData['udf33'] = $Udf33 }
            if ($PSBoundParameters.ContainsKey('Udf34')) { $HasData = $true; $RequestData['udf34'] = $Udf34 }
            if ($PSBoundParameters.ContainsKey('Udf35')) { $HasData = $true; $RequestData['udf35'] = $Udf35 }
            if ($PSBoundParameters.ContainsKey('Udf36')) { $HasData = $true; $RequestData['udf36'] = $Udf36 }
            if ($PSBoundParameters.ContainsKey('Udf37')) { $HasData = $true; $RequestData['udf37'] = $Udf37 }
            if ($PSBoundParameters.ContainsKey('Udf38')) { $HasData = $true; $RequestData['udf38'] = $Udf38 }
            if ($PSBoundParameters.ContainsKey('Udf39')) { $HasData = $true; $RequestData['udf39'] = $Udf39 }
            if ($PSBoundParameters.ContainsKey('Udf40')) { $HasData = $true; $RequestData['udf40'] = $Udf40 }
            if ($PSBoundParameters.ContainsKey('Udf41')) { $HasData = $true; $RequestData['udf41'] = $Udf41 }
            if ($PSBoundParameters.ContainsKey('Udf42')) { $HasData = $true; $RequestData['udf42'] = $Udf42 }
            if ($PSBoundParameters.ContainsKey('Udf43')) { $HasData = $true; $RequestData['udf43'] = $Udf43 }
            if ($PSBoundParameters.ContainsKey('Udf44')) { $HasData = $true; $RequestData['udf44'] = $Udf44 }
            if ($PSBoundParameters.ContainsKey('Udf45')) { $HasData = $true; $RequestData['udf45'] = $Udf45 }
            if ($PSBoundParameters.ContainsKey('Udf46')) { $HasData = $true; $RequestData['udf46'] = $Udf46 }
            if ($PSBoundParameters.ContainsKey('Udf47')) { $HasData = $true; $RequestData['udf47'] = $Udf47 }
            if ($PSBoundParameters.ContainsKey('Udf48')) { $HasData = $true; $RequestData['udf48'] = $Udf48 }
            if ($PSBoundParameters.ContainsKey('Udf49')) { $HasData = $true; $RequestData['udf49'] = $Udf49 }
            if ($PSBoundParameters.ContainsKey('Udf50')) { $HasData = $true; $RequestData['udf50'] = $Udf50 }
            if ($PSBoundParameters.ContainsKey('Udf51')) { $HasData = $true; $RequestData['udf51'] = $Udf51 }
            if ($PSBoundParameters.ContainsKey('Udf52')) { $HasData = $true; $RequestData['udf52'] = $Udf52 }
            if ($PSBoundParameters.ContainsKey('Udf53')) { $HasData = $true; $RequestData['udf53'] = $Udf53 }
            if ($PSBoundParameters.ContainsKey('Udf54')) { $HasData = $true; $RequestData['udf54'] = $Udf54 }
            if ($PSBoundParameters.ContainsKey('Udf55')) { $HasData = $true; $RequestData['udf55'] = $Udf55 }
            if ($PSBoundParameters.ContainsKey('Udf56')) { $HasData = $true; $RequestData['udf56'] = $Udf56 }
            if ($PSBoundParameters.ContainsKey('Udf57')) { $HasData = $true; $RequestData['udf57'] = $Udf57 }
            if ($PSBoundParameters.ContainsKey('Udf58')) { $HasData = $true; $RequestData['udf58'] = $Udf58 }
            if ($PSBoundParameters.ContainsKey('Udf59')) { $HasData = $true; $RequestData['udf59'] = $Udf59 }
            if ($PSBoundParameters.ContainsKey('Udf60')) { $HasData = $true; $RequestData['udf60'] = $Udf60 }
            if ($PSBoundParameters.ContainsKey('Udf61')) { $HasData = $true; $RequestData['udf61'] = $Udf61 }
            if ($PSBoundParameters.ContainsKey('Udf62')) { $HasData = $true; $RequestData['udf62'] = $Udf62 }
            if ($PSBoundParameters.ContainsKey('Udf63')) { $HasData = $true; $RequestData['udf63'] = $Udf63 }
            if ($PSBoundParameters.ContainsKey('Udf64')) { $HasData = $true; $RequestData['udf64'] = $Udf64 }
            if ($PSBoundParameters.ContainsKey('Udf65')) { $HasData = $true; $RequestData['udf65'] = $Udf65 }
            if ($PSBoundParameters.ContainsKey('Udf66')) { $HasData = $true; $RequestData['udf66'] = $Udf66 }
            if ($PSBoundParameters.ContainsKey('Udf67')) { $HasData = $true; $RequestData['udf67'] = $Udf67 }
            if ($PSBoundParameters.ContainsKey('Udf68')) { $HasData = $true; $RequestData['udf68'] = $Udf68 }
            if ($PSBoundParameters.ContainsKey('Udf69')) { $HasData = $true; $RequestData['udf69'] = $Udf69 }
            if ($PSBoundParameters.ContainsKey('Udf70')) { $HasData = $true; $RequestData['udf70'] = $Udf70 }
            if ($PSBoundParameters.ContainsKey('Udf71')) { $HasData = $true; $RequestData['udf71'] = $Udf71 }
            if ($PSBoundParameters.ContainsKey('Udf72')) { $HasData = $true; $RequestData['udf72'] = $Udf72 }
            if ($PSBoundParameters.ContainsKey('Udf73')) { $HasData = $true; $RequestData['udf73'] = $Udf73 }
            if ($PSBoundParameters.ContainsKey('Udf74')) { $HasData = $true; $RequestData['udf74'] = $Udf74 }
            if ($PSBoundParameters.ContainsKey('Udf75')) { $HasData = $true; $RequestData['udf75'] = $Udf75 }
            if ($PSBoundParameters.ContainsKey('Udf76')) { $HasData = $true; $RequestData['udf76'] = $Udf76 }
            if ($PSBoundParameters.ContainsKey('Udf77')) { $HasData = $true; $RequestData['udf77'] = $Udf77 }
            if ($PSBoundParameters.ContainsKey('Udf78')) { $HasData = $true; $RequestData['udf78'] = $Udf78 }
            if ($PSBoundParameters.ContainsKey('Udf79')) { $HasData = $true; $RequestData['udf79'] = $Udf79 }
            if ($PSBoundParameters.ContainsKey('Udf80')) { $HasData = $true; $RequestData['udf80'] = $Udf80 }
            if ($PSBoundParameters.ContainsKey('Udf81')) { $HasData = $true; $RequestData['udf81'] = $Udf81 }
            if ($PSBoundParameters.ContainsKey('Udf82')) { $HasData = $true; $RequestData['udf82'] = $Udf82 }
            if ($PSBoundParameters.ContainsKey('Udf83')) { $HasData = $true; $RequestData['udf83'] = $Udf83 }
            if ($PSBoundParameters.ContainsKey('Udf84')) { $HasData = $true; $RequestData['udf84'] = $Udf84 }
            if ($PSBoundParameters.ContainsKey('Udf85')) { $HasData = $true; $RequestData['udf85'] = $Udf85 }
            if ($PSBoundParameters.ContainsKey('Udf86')) { $HasData = $true; $RequestData['udf86'] = $Udf86 }
            if ($PSBoundParameters.ContainsKey('Udf87')) { $HasData = $true; $RequestData['udf87'] = $Udf87 }
            if ($PSBoundParameters.ContainsKey('Udf88')) { $HasData = $true; $RequestData['udf88'] = $Udf88 }
            if ($PSBoundParameters.ContainsKey('Udf89')) { $HasData = $true; $RequestData['udf89'] = $Udf89 }
            if ($PSBoundParameters.ContainsKey('Udf90')) { $HasData = $true; $RequestData['udf90'] = $Udf90 }
            if ($PSBoundParameters.ContainsKey('Udf91')) { $HasData = $true; $RequestData['udf91'] = $Udf91 }
            if ($PSBoundParameters.ContainsKey('Udf92')) { $HasData = $true; $RequestData['udf92'] = $Udf92 }
            if ($PSBoundParameters.ContainsKey('Udf93')) { $HasData = $true; $RequestData['udf93'] = $Udf93 }
            if ($PSBoundParameters.ContainsKey('Udf94')) { $HasData = $true; $RequestData['udf94'] = $Udf94 }
            if ($PSBoundParameters.ContainsKey('Udf95')) { $HasData = $true; $RequestData['udf95'] = $Udf95 }
            if ($PSBoundParameters.ContainsKey('Udf96')) { $HasData = $true; $RequestData['udf96'] = $Udf96 }
            if ($PSBoundParameters.ContainsKey('Udf97')) { $HasData = $true; $RequestData['udf97'] = $Udf97 }
            if ($PSBoundParameters.ContainsKey('Udf98')) { $HasData = $true; $RequestData['udf98'] = $Udf98 }
            if ($PSBoundParameters.ContainsKey('Udf99')) { $HasData = $true; $RequestData['udf99'] = $Udf99 }
            if ($PSBoundParameters.ContainsKey('Udf100')) { $HasData = $true; $RequestData['udf100'] = $Udf100 }
            if ($PSBoundParameters.ContainsKey('Udf101')) { $HasData = $true; $RequestData['udf101'] = $Udf101 }
            if ($PSBoundParameters.ContainsKey('Udf102')) { $HasData = $true; $RequestData['udf102'] = $Udf102 }
            if ($PSBoundParameters.ContainsKey('Udf103')) { $HasData = $true; $RequestData['udf103'] = $Udf103 }
            if ($PSBoundParameters.ContainsKey('Udf104')) { $HasData = $true; $RequestData['udf104'] = $Udf104 }
            if ($PSBoundParameters.ContainsKey('Udf105')) { $HasData = $true; $RequestData['udf105'] = $Udf105 }
            if ($PSBoundParameters.ContainsKey('Udf106')) { $HasData = $true; $RequestData['udf106'] = $Udf106 }
            if ($PSBoundParameters.ContainsKey('Udf107')) { $HasData = $true; $RequestData['udf107'] = $Udf107 }
            if ($PSBoundParameters.ContainsKey('Udf108')) { $HasData = $true; $RequestData['udf108'] = $Udf108 }
            if ($PSBoundParameters.ContainsKey('Udf109')) { $HasData = $true; $RequestData['udf109'] = $Udf109 }
            if ($PSBoundParameters.ContainsKey('Udf110')) { $HasData = $true; $RequestData['udf110'] = $Udf110 }
            if ($PSBoundParameters.ContainsKey('Udf111')) { $HasData = $true; $RequestData['udf111'] = $Udf111 }
            if ($PSBoundParameters.ContainsKey('Udf112')) { $HasData = $true; $RequestData['udf112'] = $Udf112 }
            if ($PSBoundParameters.ContainsKey('Udf113')) { $HasData = $true; $RequestData['udf113'] = $Udf113 }
            if ($PSBoundParameters.ContainsKey('Udf114')) { $HasData = $true; $RequestData['udf114'] = $Udf114 }
            if ($PSBoundParameters.ContainsKey('Udf115')) { $HasData = $true; $RequestData['udf115'] = $Udf115 }
            if ($PSBoundParameters.ContainsKey('Udf116')) { $HasData = $true; $RequestData['udf116'] = $Udf116 }
            if ($PSBoundParameters.ContainsKey('Udf117')) { $HasData = $true; $RequestData['udf117'] = $Udf117 }
            if ($PSBoundParameters.ContainsKey('Udf118')) { $HasData = $true; $RequestData['udf118'] = $Udf118 }
            if ($PSBoundParameters.ContainsKey('Udf119')) { $HasData = $true; $RequestData['udf119'] = $Udf119 }
            if ($PSBoundParameters.ContainsKey('Udf120')) { $HasData = $true; $RequestData['udf120'] = $Udf120 }
            if ($PSBoundParameters.ContainsKey('Udf121')) { $HasData = $true; $RequestData['udf121'] = $Udf121 }
            if ($PSBoundParameters.ContainsKey('Udf122')) { $HasData = $true; $RequestData['udf122'] = $Udf122 }
            if ($PSBoundParameters.ContainsKey('Udf123')) { $HasData = $true; $RequestData['udf123'] = $Udf123 }
            if ($PSBoundParameters.ContainsKey('Udf124')) { $HasData = $true; $RequestData['udf124'] = $Udf124 }
            if ($PSBoundParameters.ContainsKey('Udf125')) { $HasData = $true; $RequestData['udf125'] = $Udf125 }
            if ($PSBoundParameters.ContainsKey('Udf126')) { $HasData = $true; $RequestData['udf126'] = $Udf126 }
            if ($PSBoundParameters.ContainsKey('Udf127')) { $HasData = $true; $RequestData['udf127'] = $Udf127 }
            if ($PSBoundParameters.ContainsKey('Udf128')) { $HasData = $true; $RequestData['udf128'] = $Udf128 }
            if ($PSBoundParameters.ContainsKey('Udf129')) { $HasData = $true; $RequestData['udf129'] = $Udf129 }
            if ($PSBoundParameters.ContainsKey('Udf130')) { $HasData = $true; $RequestData['udf130'] = $Udf130 }
            if ($PSBoundParameters.ContainsKey('Udf131')) { $HasData = $true; $RequestData['udf131'] = $Udf131 }
            if ($PSBoundParameters.ContainsKey('Udf132')) { $HasData = $true; $RequestData['udf132'] = $Udf132 }
            if ($PSBoundParameters.ContainsKey('Udf133')) { $HasData = $true; $RequestData['udf133'] = $Udf133 }
            if ($PSBoundParameters.ContainsKey('Udf134')) { $HasData = $true; $RequestData['udf134'] = $Udf134 }
            if ($PSBoundParameters.ContainsKey('Udf135')) { $HasData = $true; $RequestData['udf135'] = $Udf135 }
            if ($PSBoundParameters.ContainsKey('Udf136')) { $HasData = $true; $RequestData['udf136'] = $Udf136 }
            if ($PSBoundParameters.ContainsKey('Udf137')) { $HasData = $true; $RequestData['udf137'] = $Udf137 }
            if ($PSBoundParameters.ContainsKey('Udf138')) { $HasData = $true; $RequestData['udf138'] = $Udf138 }
            if ($PSBoundParameters.ContainsKey('Udf139')) { $HasData = $true; $RequestData['udf139'] = $Udf139 }
            if ($PSBoundParameters.ContainsKey('Udf140')) { $HasData = $true; $RequestData['udf140'] = $Udf140 }
            if ($PSBoundParameters.ContainsKey('Udf141')) { $HasData = $true; $RequestData['udf141'] = $Udf141 }
            if ($PSBoundParameters.ContainsKey('Udf142')) { $HasData = $true; $RequestData['udf142'] = $Udf142 }
            if ($PSBoundParameters.ContainsKey('Udf143')) { $HasData = $true; $RequestData['udf143'] = $Udf143 }
            if ($PSBoundParameters.ContainsKey('Udf144')) { $HasData = $true; $RequestData['udf144'] = $Udf144 }
            if ($PSBoundParameters.ContainsKey('Udf145')) { $HasData = $true; $RequestData['udf145'] = $Udf145 }
            if ($PSBoundParameters.ContainsKey('Udf146')) { $HasData = $true; $RequestData['udf146'] = $Udf146 }
            if ($PSBoundParameters.ContainsKey('Udf147')) { $HasData = $true; $RequestData['udf147'] = $Udf147 }
            if ($PSBoundParameters.ContainsKey('Udf148')) { $HasData = $true; $RequestData['udf148'] = $Udf148 }
            if ($PSBoundParameters.ContainsKey('Udf149')) { $HasData = $true; $RequestData['udf149'] = $Udf149 }
            if ($PSBoundParameters.ContainsKey('Udf150')) { $HasData = $true; $RequestData['udf150'] = $Udf150 }
            if ($PSBoundParameters.ContainsKey('Udf151')) { $HasData = $true; $RequestData['udf151'] = $Udf151 }
            if ($PSBoundParameters.ContainsKey('Udf152')) { $HasData = $true; $RequestData['udf152'] = $Udf152 }
            if ($PSBoundParameters.ContainsKey('Udf153')) { $HasData = $true; $RequestData['udf153'] = $Udf153 }
            if ($PSBoundParameters.ContainsKey('Udf154')) { $HasData = $true; $RequestData['udf154'] = $Udf154 }
            if ($PSBoundParameters.ContainsKey('Udf155')) { $HasData = $true; $RequestData['udf155'] = $Udf155 }
            if ($PSBoundParameters.ContainsKey('Udf156')) { $HasData = $true; $RequestData['udf156'] = $Udf156 }
            if ($PSBoundParameters.ContainsKey('Udf157')) { $HasData = $true; $RequestData['udf157'] = $Udf157 }
            if ($PSBoundParameters.ContainsKey('Udf158')) { $HasData = $true; $RequestData['udf158'] = $Udf158 }
            if ($PSBoundParameters.ContainsKey('Udf159')) { $HasData = $true; $RequestData['udf159'] = $Udf159 }
            if ($PSBoundParameters.ContainsKey('Udf160')) { $HasData = $true; $RequestData['udf160'] = $Udf160 }
            if ($PSBoundParameters.ContainsKey('Udf161')) { $HasData = $true; $RequestData['udf161'] = $Udf161 }
            if ($PSBoundParameters.ContainsKey('Udf162')) { $HasData = $true; $RequestData['udf162'] = $Udf162 }
            if ($PSBoundParameters.ContainsKey('Udf163')) { $HasData = $true; $RequestData['udf163'] = $Udf163 }
            if ($PSBoundParameters.ContainsKey('Udf164')) { $HasData = $true; $RequestData['udf164'] = $Udf164 }
            if ($PSBoundParameters.ContainsKey('Udf165')) { $HasData = $true; $RequestData['udf165'] = $Udf165 }
            if ($PSBoundParameters.ContainsKey('Udf166')) { $HasData = $true; $RequestData['udf166'] = $Udf166 }
            if ($PSBoundParameters.ContainsKey('Udf167')) { $HasData = $true; $RequestData['udf167'] = $Udf167 }
            if ($PSBoundParameters.ContainsKey('Udf168')) { $HasData = $true; $RequestData['udf168'] = $Udf168 }
            if ($PSBoundParameters.ContainsKey('Udf169')) { $HasData = $true; $RequestData['udf169'] = $Udf169 }
            if ($PSBoundParameters.ContainsKey('Udf170')) { $HasData = $true; $RequestData['udf170'] = $Udf170 }
            if ($PSBoundParameters.ContainsKey('Udf171')) { $HasData = $true; $RequestData['udf171'] = $Udf171 }
            if ($PSBoundParameters.ContainsKey('Udf172')) { $HasData = $true; $RequestData['udf172'] = $Udf172 }
            if ($PSBoundParameters.ContainsKey('Udf173')) { $HasData = $true; $RequestData['udf173'] = $Udf173 }
            if ($PSBoundParameters.ContainsKey('Udf174')) { $HasData = $true; $RequestData['udf174'] = $Udf174 }
            if ($PSBoundParameters.ContainsKey('Udf175')) { $HasData = $true; $RequestData['udf175'] = $Udf175 }
            if ($PSBoundParameters.ContainsKey('Udf176')) { $HasData = $true; $RequestData['udf176'] = $Udf176 }
            if ($PSBoundParameters.ContainsKey('Udf177')) { $HasData = $true; $RequestData['udf177'] = $Udf177 }
            if ($PSBoundParameters.ContainsKey('Udf178')) { $HasData = $true; $RequestData['udf178'] = $Udf178 }
            if ($PSBoundParameters.ContainsKey('Udf179')) { $HasData = $true; $RequestData['udf179'] = $Udf179 }
            if ($PSBoundParameters.ContainsKey('Udf180')) { $HasData = $true; $RequestData['udf180'] = $Udf180 }
            if ($PSBoundParameters.ContainsKey('Udf181')) { $HasData = $true; $RequestData['udf181'] = $Udf181 }
            if ($PSBoundParameters.ContainsKey('Udf182')) { $HasData = $true; $RequestData['udf182'] = $Udf182 }
            if ($PSBoundParameters.ContainsKey('Udf183')) { $HasData = $true; $RequestData['udf183'] = $Udf183 }
            if ($PSBoundParameters.ContainsKey('Udf184')) { $HasData = $true; $RequestData['udf184'] = $Udf184 }
            if ($PSBoundParameters.ContainsKey('Udf185')) { $HasData = $true; $RequestData['udf185'] = $Udf185 }
            if ($PSBoundParameters.ContainsKey('Udf186')) { $HasData = $true; $RequestData['udf186'] = $Udf186 }
            if ($PSBoundParameters.ContainsKey('Udf187')) { $HasData = $true; $RequestData['udf187'] = $Udf187 }
            if ($PSBoundParameters.ContainsKey('Udf188')) { $HasData = $true; $RequestData['udf188'] = $Udf188 }
            if ($PSBoundParameters.ContainsKey('Udf189')) { $HasData = $true; $RequestData['udf189'] = $Udf189 }
            if ($PSBoundParameters.ContainsKey('Udf190')) { $HasData = $true; $RequestData['udf190'] = $Udf190 }
            if ($PSBoundParameters.ContainsKey('Udf191')) { $HasData = $true; $RequestData['udf191'] = $Udf191 }
            if ($PSBoundParameters.ContainsKey('Udf192')) { $HasData = $true; $RequestData['udf192'] = $Udf192 }
            if ($PSBoundParameters.ContainsKey('Udf193')) { $HasData = $true; $RequestData['udf193'] = $Udf193 }
            if ($PSBoundParameters.ContainsKey('Udf194')) { $HasData = $true; $RequestData['udf194'] = $Udf194 }
            if ($PSBoundParameters.ContainsKey('Udf195')) { $HasData = $true; $RequestData['udf195'] = $Udf195 }
            if ($PSBoundParameters.ContainsKey('Udf196')) { $HasData = $true; $RequestData['udf196'] = $Udf196 }
            if ($PSBoundParameters.ContainsKey('Udf197')) { $HasData = $true; $RequestData['udf197'] = $Udf197 }
            if ($PSBoundParameters.ContainsKey('Udf198')) { $HasData = $true; $RequestData['udf198'] = $Udf198 }
            if ($PSBoundParameters.ContainsKey('Udf199')) { $HasData = $true; $RequestData['udf199'] = $Udf199 }
            if ($PSBoundParameters.ContainsKey('Udf200')) { $HasData = $true; $RequestData['udf200'] = $Udf200 }
            if ($PSBoundParameters.ContainsKey('Udf201')) { $HasData = $true; $RequestData['udf201'] = $Udf201 }
            if ($PSBoundParameters.ContainsKey('Udf202')) { $HasData = $true; $RequestData['udf202'] = $Udf202 }
            if ($PSBoundParameters.ContainsKey('Udf203')) { $HasData = $true; $RequestData['udf203'] = $Udf203 }
            if ($PSBoundParameters.ContainsKey('Udf204')) { $HasData = $true; $RequestData['udf204'] = $Udf204 }
            if ($PSBoundParameters.ContainsKey('Udf205')) { $HasData = $true; $RequestData['udf205'] = $Udf205 }
            if ($PSBoundParameters.ContainsKey('Udf206')) { $HasData = $true; $RequestData['udf206'] = $Udf206 }
            if ($PSBoundParameters.ContainsKey('Udf207')) { $HasData = $true; $RequestData['udf207'] = $Udf207 }
            if ($PSBoundParameters.ContainsKey('Udf208')) { $HasData = $true; $RequestData['udf208'] = $Udf208 }
            if ($PSBoundParameters.ContainsKey('Udf209')) { $HasData = $true; $RequestData['udf209'] = $Udf209 }
            if ($PSBoundParameters.ContainsKey('Udf210')) { $HasData = $true; $RequestData['udf210'] = $Udf210 }
            if ($PSBoundParameters.ContainsKey('Udf211')) { $HasData = $true; $RequestData['udf211'] = $Udf211 }
            if ($PSBoundParameters.ContainsKey('Udf212')) { $HasData = $true; $RequestData['udf212'] = $Udf212 }
            if ($PSBoundParameters.ContainsKey('Udf213')) { $HasData = $true; $RequestData['udf213'] = $Udf213 }
            if ($PSBoundParameters.ContainsKey('Udf214')) { $HasData = $true; $RequestData['udf214'] = $Udf214 }
            if ($PSBoundParameters.ContainsKey('Udf215')) { $HasData = $true; $RequestData['udf215'] = $Udf215 }
            if ($PSBoundParameters.ContainsKey('Udf216')) { $HasData = $true; $RequestData['udf216'] = $Udf216 }
            if ($PSBoundParameters.ContainsKey('Udf217')) { $HasData = $true; $RequestData['udf217'] = $Udf217 }
            if ($PSBoundParameters.ContainsKey('Udf218')) { $HasData = $true; $RequestData['udf218'] = $Udf218 }
            if ($PSBoundParameters.ContainsKey('Udf219')) { $HasData = $true; $RequestData['udf219'] = $Udf219 }
            if ($PSBoundParameters.ContainsKey('Udf220')) { $HasData = $true; $RequestData['udf220'] = $Udf220 }
            if ($PSBoundParameters.ContainsKey('Udf221')) { $HasData = $true; $RequestData['udf221'] = $Udf221 }
            if ($PSBoundParameters.ContainsKey('Udf222')) { $HasData = $true; $RequestData['udf222'] = $Udf222 }
            if ($PSBoundParameters.ContainsKey('Udf223')) { $HasData = $true; $RequestData['udf223'] = $Udf223 }
            if ($PSBoundParameters.ContainsKey('Udf224')) { $HasData = $true; $RequestData['udf224'] = $Udf224 }
            if ($PSBoundParameters.ContainsKey('Udf225')) { $HasData = $true; $RequestData['udf225'] = $Udf225 }
            if ($PSBoundParameters.ContainsKey('Udf226')) { $HasData = $true; $RequestData['udf226'] = $Udf226 }
            if ($PSBoundParameters.ContainsKey('Udf227')) { $HasData = $true; $RequestData['udf227'] = $Udf227 }
            if ($PSBoundParameters.ContainsKey('Udf228')) { $HasData = $true; $RequestData['udf228'] = $Udf228 }
            if ($PSBoundParameters.ContainsKey('Udf229')) { $HasData = $true; $RequestData['udf229'] = $Udf229 }
            if ($PSBoundParameters.ContainsKey('Udf230')) { $HasData = $true; $RequestData['udf230'] = $Udf230 }
            if ($PSBoundParameters.ContainsKey('Udf231')) { $HasData = $true; $RequestData['udf231'] = $Udf231 }
            if ($PSBoundParameters.ContainsKey('Udf232')) { $HasData = $true; $RequestData['udf232'] = $Udf232 }
            if ($PSBoundParameters.ContainsKey('Udf233')) { $HasData = $true; $RequestData['udf233'] = $Udf233 }
            if ($PSBoundParameters.ContainsKey('Udf234')) { $HasData = $true; $RequestData['udf234'] = $Udf234 }
            if ($PSBoundParameters.ContainsKey('Udf235')) { $HasData = $true; $RequestData['udf235'] = $Udf235 }
            if ($PSBoundParameters.ContainsKey('Udf236')) { $HasData = $true; $RequestData['udf236'] = $Udf236 }
            if ($PSBoundParameters.ContainsKey('Udf237')) { $HasData = $true; $RequestData['udf237'] = $Udf237 }
            if ($PSBoundParameters.ContainsKey('Udf238')) { $HasData = $true; $RequestData['udf238'] = $Udf238 }
            if ($PSBoundParameters.ContainsKey('Udf239')) { $HasData = $true; $RequestData['udf239'] = $Udf239 }
            if ($PSBoundParameters.ContainsKey('Udf240')) { $HasData = $true; $RequestData['udf240'] = $Udf240 }
            if ($PSBoundParameters.ContainsKey('Udf241')) { $HasData = $true; $RequestData['udf241'] = $Udf241 }
            if ($PSBoundParameters.ContainsKey('Udf242')) { $HasData = $true; $RequestData['udf242'] = $Udf242 }
            if ($PSBoundParameters.ContainsKey('Udf243')) { $HasData = $true; $RequestData['udf243'] = $Udf243 }
            if ($PSBoundParameters.ContainsKey('Udf244')) { $HasData = $true; $RequestData['udf244'] = $Udf244 }
            if ($PSBoundParameters.ContainsKey('Udf245')) { $HasData = $true; $RequestData['udf245'] = $Udf245 }
            if ($PSBoundParameters.ContainsKey('Udf246')) { $HasData = $true; $RequestData['udf246'] = $Udf246 }
            if ($PSBoundParameters.ContainsKey('Udf247')) { $HasData = $true; $RequestData['udf247'] = $Udf247 }
            if ($PSBoundParameters.ContainsKey('Udf248')) { $HasData = $true; $RequestData['udf248'] = $Udf248 }
            if ($PSBoundParameters.ContainsKey('Udf249')) { $HasData = $true; $RequestData['udf249'] = $Udf249 }
            if ($PSBoundParameters.ContainsKey('Udf250')) { $HasData = $true; $RequestData['udf250'] = $Udf250 }
            if ($PSBoundParameters.ContainsKey('Udf251')) { $HasData = $true; $RequestData['udf251'] = $Udf251 }
            if ($PSBoundParameters.ContainsKey('Udf252')) { $HasData = $true; $RequestData['udf252'] = $Udf252 }
            if ($PSBoundParameters.ContainsKey('Udf253')) { $HasData = $true; $RequestData['udf253'] = $Udf253 }
            if ($PSBoundParameters.ContainsKey('Udf254')) { $HasData = $true; $RequestData['udf254'] = $Udf254 }
            if ($PSBoundParameters.ContainsKey('Udf255')) { $HasData = $true; $RequestData['udf255'] = $Udf255 }
            if ($PSBoundParameters.ContainsKey('Udf256')) { $HasData = $true; $RequestData['udf256'] = $Udf256 }
            if ($PSBoundParameters.ContainsKey('Udf257')) { $HasData = $true; $RequestData['udf257'] = $Udf257 }
            if ($PSBoundParameters.ContainsKey('Udf258')) { $HasData = $true; $RequestData['udf258'] = $Udf258 }
            if ($PSBoundParameters.ContainsKey('Udf259')) { $HasData = $true; $RequestData['udf259'] = $Udf259 }
            if ($PSBoundParameters.ContainsKey('Udf260')) { $HasData = $true; $RequestData['udf260'] = $Udf260 }
            if ($PSBoundParameters.ContainsKey('Udf261')) { $HasData = $true; $RequestData['udf261'] = $Udf261 }
            if ($PSBoundParameters.ContainsKey('Udf262')) { $HasData = $true; $RequestData['udf262'] = $Udf262 }
            if ($PSBoundParameters.ContainsKey('Udf263')) { $HasData = $true; $RequestData['udf263'] = $Udf263 }
            if ($PSBoundParameters.ContainsKey('Udf264')) { $HasData = $true; $RequestData['udf264'] = $Udf264 }
            if ($PSBoundParameters.ContainsKey('Udf265')) { $HasData = $true; $RequestData['udf265'] = $Udf265 }
            if ($PSBoundParameters.ContainsKey('Udf266')) { $HasData = $true; $RequestData['udf266'] = $Udf266 }
            if ($PSBoundParameters.ContainsKey('Udf267')) { $HasData = $true; $RequestData['udf267'] = $Udf267 }
            if ($PSBoundParameters.ContainsKey('Udf268')) { $HasData = $true; $RequestData['udf268'] = $Udf268 }
            if ($PSBoundParameters.ContainsKey('Udf269')) { $HasData = $true; $RequestData['udf269'] = $Udf269 }
            if ($PSBoundParameters.ContainsKey('Udf270')) { $HasData = $true; $RequestData['udf270'] = $Udf270 }
            if ($PSBoundParameters.ContainsKey('Udf271')) { $HasData = $true; $RequestData['udf271'] = $Udf271 }
            if ($PSBoundParameters.ContainsKey('Udf272')) { $HasData = $true; $RequestData['udf272'] = $Udf272 }
            if ($PSBoundParameters.ContainsKey('Udf273')) { $HasData = $true; $RequestData['udf273'] = $Udf273 }
            if ($PSBoundParameters.ContainsKey('Udf274')) { $HasData = $true; $RequestData['udf274'] = $Udf274 }
            if ($PSBoundParameters.ContainsKey('Udf275')) { $HasData = $true; $RequestData['udf275'] = $Udf275 }
            if ($PSBoundParameters.ContainsKey('Udf276')) { $HasData = $true; $RequestData['udf276'] = $Udf276 }
            if ($PSBoundParameters.ContainsKey('Udf277')) { $HasData = $true; $RequestData['udf277'] = $Udf277 }
            if ($PSBoundParameters.ContainsKey('Udf278')) { $HasData = $true; $RequestData['udf278'] = $Udf278 }
            if ($PSBoundParameters.ContainsKey('Udf279')) { $HasData = $true; $RequestData['udf279'] = $Udf279 }
            if ($PSBoundParameters.ContainsKey('Udf280')) { $HasData = $true; $RequestData['udf280'] = $Udf280 }
            if ($PSBoundParameters.ContainsKey('Udf281')) { $HasData = $true; $RequestData['udf281'] = $Udf281 }
            if ($PSBoundParameters.ContainsKey('Udf282')) { $HasData = $true; $RequestData['udf282'] = $Udf282 }
            if ($PSBoundParameters.ContainsKey('Udf283')) { $HasData = $true; $RequestData['udf283'] = $Udf283 }
            if ($PSBoundParameters.ContainsKey('Udf284')) { $HasData = $true; $RequestData['udf284'] = $Udf284 }
            if ($PSBoundParameters.ContainsKey('Udf285')) { $HasData = $true; $RequestData['udf285'] = $Udf285 }
            if ($PSBoundParameters.ContainsKey('Udf286')) { $HasData = $true; $RequestData['udf286'] = $Udf286 }
            if ($PSBoundParameters.ContainsKey('Udf287')) { $HasData = $true; $RequestData['udf287'] = $Udf287 }
            if ($PSBoundParameters.ContainsKey('Udf288')) { $HasData = $true; $RequestData['udf288'] = $Udf288 }
            if ($PSBoundParameters.ContainsKey('Udf289')) { $HasData = $true; $RequestData['udf289'] = $Udf289 }
            if ($PSBoundParameters.ContainsKey('Udf290')) { $HasData = $true; $RequestData['udf290'] = $Udf290 }
            if ($PSBoundParameters.ContainsKey('Udf291')) { $HasData = $true; $RequestData['udf291'] = $Udf291 }
            if ($PSBoundParameters.ContainsKey('Udf292')) { $HasData = $true; $RequestData['udf292'] = $Udf292 }
            if ($PSBoundParameters.ContainsKey('Udf293')) { $HasData = $true; $RequestData['udf293'] = $Udf293 }
            if ($PSBoundParameters.ContainsKey('Udf294')) { $HasData = $true; $RequestData['udf294'] = $Udf294 }
            if ($PSBoundParameters.ContainsKey('Udf295')) { $HasData = $true; $RequestData['udf295'] = $Udf295 }
            if ($PSBoundParameters.ContainsKey('Udf296')) { $HasData = $true; $RequestData['udf296'] = $Udf296 }
            if ($PSBoundParameters.ContainsKey('Udf297')) { $HasData = $true; $RequestData['udf297'] = $Udf297 }
            if ($PSBoundParameters.ContainsKey('Udf298')) { $HasData = $true; $RequestData['udf298'] = $Udf298 }
            if ($PSBoundParameters.ContainsKey('Udf299')) { $HasData = $true; $RequestData['udf299'] = $Udf299 }
            if ($PSBoundParameters.ContainsKey('Udf300')) { $HasData = $true; $RequestData['udf300'] = $Udf300 }
        }
        if (-not $HasData) { throw "[ $FunctionName ] - Define at least one field parameter (such as -Udf1, -Udf2) or the -Data parameter" }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            Invoke-DattoRMMRequest @InvokeParams
        }

    }

    end {}

}
