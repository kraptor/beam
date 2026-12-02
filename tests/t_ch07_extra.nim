# Extra tests for bugs found after implementing the book chapters.
# These tests are not part of the test suite of "The Ray Tracer Challenge";
# they cover behaviour that the book tests do not exercise.
# Each test name starts with [bug] and the comment states what was wrong.

import unittest
import math

import beam/api


suite "Chapter 7 extra tests (bugs found later)":
    test "[bug] lighting when the light is at the shaded point":
        # bug: the direction to the light was normalize(light.position - point),
        # a zero vector, so the light vector was NaN and the diffuse and specular
        # contributions depended on comparisons with NaN. The result was ambient
        # only by accident, not by design.
        let
            m = material()
            s = sphere()
            light = point_light(point(0, 0, 0), color(1, 1, 1))

        check: lighting(m, s.Entity, light, point(0, 0, 0), vector(0, 0, -1), vector(0, 0, 1)) ~= color(0.1, 0.1, 0.1)
