# Extra tests for bugs found after implementing the book chapters.
# These tests are not part of the test suite of "The Ray Tracer Challenge";
# they cover behaviour that the book tests do not exercise.
# Each test name starts with [bug] and the comment states what was wrong.

import unittest
import math

import beam/api


suite "Chapter 8 extra tests (bugs found later)":
    test "[bug] the shadow is checked per light, not for all lights at once":
        var w = world()

        let
            target = sphere()
            occluder = sphere().translate(0, 0, -5)
            light1 = point_light(point(0, 0, -10), color(1, 1, 1))
            light2 = point_light(point(5, 5, -10), color(1, 1, 1))

        w.entities.add([target.Entity, occluder.Entity])
        w.lights.add([light1, light2])

        let
            r = ray(point(0, 0, -5), vector(0, 0, 1))
            i = intersection(4, target)
            comps = prepare_computations(i, r)

        # light1 is occluded by the occluder, light2 illuminates the point
        check w.is_shadowed_by(comps.point, light1) == true
        check w.is_shadowed_by(comps.point, light2) == false

        # bug: is_shadowed() returned true for the whole world, so light2
        # contributed only its ambient term and the result was (0.1, 0.1, 0.1)
        # per light, that is (0.2, 0.2, 0.2) for the two lights.
        check shade_hit(w, comps) ~= color(0.90770, 0.90770, 0.90770)
