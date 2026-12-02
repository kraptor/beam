# Extra tests for bugs found after implementing the book chapters.
# These tests are not part of the test suite of "The Ray Tracer Challenge";
# they cover behaviour that the book tests do not exercise.
# Each test name starts with [bug] and the comment states what was wrong.

import unittest
import math

import beam/api


suite "Chapter 11 extra tests (bugs found later)":
    test "[bug] shade_hit() adds reflection once, not once per light":
        var w = default_world()
        w.lights.add(point_light(point(0, 0, -10), color(1, 1, 1)))

        let shape = plane(
            material = material(reflective=0.5),
            transform = translation(0, -1, 0),
        )
        w.entities.add(shape.Entity)

        let
            r = ray(point(0, 0, -3), vector(0, -sqrt(2.0)/2, sqrt(2.0)/2))
            i = intersection(sqrt(2.0), shape)
            comps = prepare_computations(i, r)

        # bug: the reflection was added once per light.
        # expected with two lights = lighting per light + reflection once.
        # with the buggy code this gives (1.91875, 2.17392, 1.66358).
        check shade_hit(w, comps) ~= color(1.40840, 1.53599, 1.28082)
