# Extra tests for bugs found after implementing the book chapters.
# These tests are not part of the test suite of "The Ray Tracer Challenge";
# they cover behaviour that the book tests do not exercise.
# Each test name starts with [bug] and the comment states what was wrong.

import unittest
import math

import beam/api


suite "Chapter 4 extra tests (bugs found later)":
    test "[bug] normalize() on a black color divides by zero":
        # bug: max([r, g, b]) is 0 for black, so each channel was divided by 0
        # and the result was NaN. Writing such a color to a PPM produced values
        # like 9223372036854775808, which is not a valid PPM value.
        check: normalize(Color.BLACK) == Color.BLACK

        # the normal case must keep working
        check: normalize(color(0.2, 0.1, 0.05)) ~= color(1.0, 0.5, 0.25)

    test "[bug] normalize() must not produce NaN for any channel":
        let c = normalize(Color.BLACK)
        check: not (c.r.isnan or c.g.isnan or c.b.isnan)
