import 'package:flutter/material.dart';

import '../models/model.dart';
import '../theme/palet.dart';

Color warnaStatus(Palet p, Status s) => switch (s) {
      Status.berhasil => p.aksen2,
      Status.sebagian => p.aksen,
      Status.belum => p.kartu,
      Status.dilewati => p.pemisah,
    };

IconData ikonStatus(Status s) => switch (s) {
      Status.berhasil => Icons.check_circle_rounded,
      Status.sebagian => Icons.timelapse_rounded,
      Status.belum => Icons.radio_button_unchecked,
      Status.dilewati => Icons.skip_next_rounded,
    };
