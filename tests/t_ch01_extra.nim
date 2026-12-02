# Extra tests for bugs found after implementing the book chapters.
# These tests are not part of the test suite of "The Ray Tracer Challenge";
# they cover behaviour that the book tests do not exercise.
# Each test name starts with [bug] and the comment states what was wrong.

import unittest
import math

import beam/api


suite "Chapter 1 extra tests (bugs found later)":
    test "[bug] normalize() of a zero vector divides by zero":
        # bug: normalize() divided by the magnitude, which is 0 for a zero
        # vector, so every channel became NaN.
        let v = normalize(vector(0, 0, 0))

        check: not (v.x.isnan or v.y.isnan or v.z.isnan)
        check: v ~= vector(0, 0, 0)

    test "[bug] normalize() keeps working for normal vectors":
        check: normalize(vector(4, 1, 2)) ~= vector(4/sqrt(21.0), 1/sqrt(21.0), 2/sqrt(21.0))
